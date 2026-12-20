//  PuzzleQuestionView.swift
//  MindCrack

import SwiftUI

enum AnswerStampState {
    case none
    case success
    case failure
}

struct PuzzleQuestionView: View {
    @State private var userAnswer: String = ""
    @State var viewModel: PuzzleQuestionViewModel
    @State private var stampState: AnswerStampState = .none
    @State private var isProcessingAnswer: Bool = false
    // REMOVED: @State private var bubbleSpeechText (now handled by viewModel.doodleSpeechText)
    @State private var n = 0
    
    var body: some View {
        ScrollView(showsIndicators: false) {
            ZStack {
                VStack(spacing: 20) {
                    // MARK: - 1. Top Navigation Bar
                    HStack {
                        Text(.questionNumber(viewModel.currentPuzzle.id))
                            .font(.headline)
                            .bold()
                            .foregroundStyle(.white)
                        Spacer()
                        StreakBadge()
                    }
                    .padding(.horizontal)
                    
                    // MARK: - 2. Segmented Progress Bars
                    AttemptsIndicatorView(maxAttempts: 3, remainingAttempts: viewModel.remainingAttempts)
                    
                    // MARK: - 3. Header Section (Tags, Title & Mascot)
                    HStack(alignment: .top) {
                        VStack(alignment: .leading, spacing: 12) {
                            HStack(spacing: 8) {
                                BadgeView(name: viewModel.currentPuzzle.category.categoryName, color: Color(viewModel.currentPuzzle.category.categoryColor1))
                                BadgeView(name: viewModel.currentPuzzle.difficulty.rawValue, color: viewModel.currentPuzzle.difficulty.color)
                            }
                            
                            Text(viewModel.currentPuzzle.title)
                                .font(.title)
                                .bold()
                                .foregroundStyle(.white)
                        }
                        
                        Spacer()
                        DoodleTalkView(clip: .long, trigger: viewModel.animateDoodle).frame(width: 100)
                            .onTapGesture {
                                viewModel.showHint()
                            }
                    }
                    .accessibilityHidden(viewModel.showBubbleSpeech) // Prevents screen readers from reading hidden header
                    .overlay {
                        if viewModel.showBubbleSpeech {
                            SpeechBubbleView(speechText: viewModel.doodleSpeechText) // UPDATED: Reads directly from ViewModel
                                .transition(.scale(scale: 0.95).combined(with: .opacity))
                                .padding(.trailing, 68)
                                .onTapGesture {
                                    viewModel.dismissSpeech() // UPDATED: Also cancels the auto-dismiss timer on tap
                                }
                        }
                    }
                    .animation(.smooth(duration: 0.3), value: viewModel.showBubbleSpeech)
                    .padding(.horizontal)
                    .padding(.top, 8)
                    .zIndex(100) // Guarantees rendering on top of QuestionCard
                    
                    // MARK: - 4. Question Card & Input
                    QuestionCard(
                        question: viewModel.currentPuzzle.question,
                        leftGradientColor: Color(viewModel.currentPuzzle.category.categoryColor1),
                        rightGradientColor: Color(viewModel.currentPuzzle.category.categoryColor2),
                        isImage: viewModel.currentPuzzle.questionType == .image
                    ).padding(.horizontal)
                        .overlay {
                            if stampState != .none {
                                Color.black.opacity(0.4)
                                    .clipShape(RoundedRectangle(cornerRadius: 20)) // match QuestionCard's actual corner radius
                            }
                        }
                    
                    AnswerTextField(text: $userAnswer, isError: Binding(
                        get: { viewModel.answerState == .wrong },
                        set: { newValue in
                            viewModel.answerState = .none
                        }
                    ))
                    .shake(trigger: viewModel.remainingAttempts)
                    .sensoryFeedback(.error, trigger: viewModel.remainingAttempts)
                    .disabled(isProcessingAnswer)
                    
                    // MARK: - 5. Submit Button & Hint Link
                    VStack(spacing: 12) {
                        AppButton(title: viewModel.questionState == .inProgress ? "submit.button.text" : "next.button", isLoading: isProcessingAnswer, isDisabled: false, action: {
                            if viewModel.questionState == .inProgress {
                                handleSubmission()
                            } else {
                                viewModel.goToNextPuzzle()
                            }
                        })
                        
                        Button(action: {
                            viewModel.showHint()
                        }) {
                            Text("hint.button.text")
                                .font(.caption)
                                .foregroundStyle(Color("grey"))
                        }
                    }
                    .padding(.horizontal)
                    .padding(.bottom, 16)
                }
                
                // MARK: - 6. Stamp Animation Overlay
                if stampState != .none {
                    stampOverlayView
                        .transition(.scale(scale: 2).combined(with: .opacity))
                        .zIndex(10)
                }
            }
            .id(viewModel.currentPuzzle.id)
            .transition(
                .asymmetric(
                    insertion: .move(edge: .trailing).combined(with: .opacity),
                    removal: .move(edge: .leading).combined(with: .opacity)
                )
            )
        }
        .background {
            Color("DarkBg")
                .ignoresSafeArea()
            DotsView()
                .ignoresSafeArea()
        }
        .onAppear {
            viewModel.reset()
        }
    }
    
    // MARK: - Stamp View Component
    @ViewBuilder
    private var stampOverlayView: some View {
        Group {
            if stampState == .success {
                Image("correct_stamp")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 300, height: 300)
                    .shadow(color: .green.opacity(0.4), radius: 12)
            } else if stampState == .failure {
                Image("failed_stamp")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 300, height: 300)
                    .shadow(color: .red.opacity(0.4), radius: 12)
            }
        }
    }
    
    // MARK: - Submission Logic
    private func handleSubmission() {
        guard !isProcessingAnswer else { return }
        guard !userAnswer.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else { return }
        
        viewModel.validateAnswer(answer: userAnswer)
        
        switch viewModel.questionState {
        case .passed:
            SoundManager.shared.playSuccess()
            triggerStampSequence(state: .success, advancePuzzle: true)
        case .failed:
            SoundManager.shared.playFailure()
            triggerStampSequence(state: .failure, advancePuzzle: false)
        case .inProgress:
            break // wrong guess, attempts remain — ViewModel already set doodleSpeechText & showBubbleSpeech
        }
    }
    
    private func triggerStampSequence(state: AnswerStampState, advancePuzzle: Bool) {
        withAnimation(.bouncy(duration: 0.6)) {
            stampState = state
        }

        Task {
            // Only explain after a failure. A success taunt can go here later.
            if !advancePuzzle {
                try? await Task.sleep(for: .seconds(0.3))
                viewModel.presentSpeech(viewModel.currentPuzzle.explanation)
            }

            try? await Task.sleep(for: .seconds(1.0))

            withAnimation(.easeOut(duration: 0.3)) {
                stampState = .none
            }
            userAnswer = ""

            if advancePuzzle {
                viewModel.goToNextPuzzle()
            }
        }
    }
    
}
//#Preview {
//    PuzzleQuestionView(viewModel: PuzzleQuestionViewModel(currentPuzzle: PuzzleManager.shared.currentResumePuzzle))
//}
struct ShakeEffect: GeometryEffect {
    var travelDistance: CGFloat = 10
    var numberOfShakes: CGFloat = 5
    var animatableData: CGFloat
    
    func effectValue(size: CGSize) -> ProjectionTransform {
        let translation = travelDistance * sin(animatableData * .pi * numberOfShakes)
        return ProjectionTransform(CGAffineTransform(translationX: translation, y: 0))
    }
}

extension View {
    /// Shakes the view horizontally whenever the trigger count increases.
    func shake(trigger: Int) -> some View {
        self.modifier(ShakeEffect(animatableData: CGFloat(trigger)))
    }
}
