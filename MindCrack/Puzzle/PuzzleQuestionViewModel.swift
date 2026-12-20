//
//  PuzzleQuestionViewModel.swift
//  MindCrack
//
//  Created by IHEB DEBBECH on 8/8/2026.
//
//
//  PuzzleQuestionViewModel.swift
//  MindCrack
//
//  Created by IHEB DEBBECH on 8/8/2026.
//
import SwiftUI

enum AnswerState {
    case correct
    case wrong
    case none
}

enum QuestionState {
    case inProgress
    case passed
    case failed
}

@MainActor
@Observable
final class PuzzleQuestionViewModel {
    var currentPuzzle: Puzzle
    var currentHintNumber: Int = 0

    var answerState: AnswerState = .none
    var questionState: QuestionState = .inProgress
    var remainingAttempts: Int = 3
    var showBubbleSpeech: Bool = false
    var doodleSpeechText: String = ""
    var hintText: String = ""
    var failText: String = ""
    var animateDoodle: Int = 0

    private var lastTaunt: String?
    private var speechDismissTask: Task<Void, Never>?

    private static let retryTaunts: [String] = [
        "Stuck? There's a hint button right down there.",
        "I’m judging you silently right now.",
        "Read every word again. Slowly this time.",
        "Overthinking it. Way overthinking it.",
        "You're closer than you think. Read it once more.",
        "Let’s pretend I didn't see that answer.....",
        "Not quite—try flipping your perspective."
    ]

    init(currentPuzzle: Puzzle) {
        self.currentPuzzle = currentPuzzle
        currentHintNumber = 0
    }

    // MARK: - Answer validation

    func validateAnswer(answer: String) {
        guard questionState == .inProgress else { return }

        let trimmedAnswer = answer.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedAnswer.isEmpty else { return }

        if trimmedAnswer.lowercased() == currentPuzzle.correctAnswer.lowercased() {
            answerState = .correct
            questionState = .passed
            dismissSpeech()
            PuzzleManager.shared.markAsSolved(currentPuzzle.id)
            LevelManager.shared.addXP(for: currentPuzzle.difficulty)
        } else {
            remainingAttempts -= 1
            answerState = .wrong

            if remainingAttempts <= 0 {
                questionState = .failed
                dismissSpeech()
            } else {
                presentSpeech(failText, autoDismissAfter: 3.5)
                pickNextTaunt()
            }
        }
    }

    // MARK: - Speech

    /// Shows the bubble immediately. The audio plays when it is ready,
    /// but only if this same bubble is still on screen.
    func presentSpeech(
        _ text: String,
        autoDismissAfter seconds: Double? = nil,
        onDismiss: (() -> Void)? = nil
    ) {
        speechDismissTask?.cancel()
        doodleSpeechText = text

        withAnimation(.default) {
            showBubbleSpeech = true
            animateDoodle += 1
        }

        Task { @MainActor [weak self] in
            await PuzzleManager.shared.playSpeech(text) {
                self?.showBubbleSpeech == true && self?.doodleSpeechText == text
            }
        }

        guard let seconds else { return }

        speechDismissTask = Task { @MainActor in
            try? await Task.sleep(for: .seconds(seconds))
            guard !Task.isCancelled else { return }

            if showBubbleSpeech {
                showBubbleSpeech = false
                onDismiss?()
            }
        }
    }

    /// Picks the next taunt text. Hints are rendered by PuzzleManager.
    func pickNextTaunt() {
        failText = nextRandomTaunt()
    }

    /// Updates `hintText` from `currentHintNumber`. Audio is already queued by PuzzleManager.
    func updateHintText() {
        guard currentPuzzle.hint.indices.contains(currentHintNumber) else { return }
        hintText = currentPuzzle.hint[currentHintNumber]
    }

    func dismissSpeech() {
        speechDismissTask?.cancel()
        showBubbleSpeech = false
        SpeechManager.shared.stop()
    }

    func showHint() {
        guard questionState == .inProgress,
              currentPuzzle.hint.indices.contains(currentHintNumber) else { return }

        let text = currentPuzzle.hint[currentHintNumber]
        guard !text.isEmpty else { return }

        presentSpeech(text, autoDismissAfter: Self.displayTime(for: text))

        if currentHintNumber < currentPuzzle.hint.count - 1 {
            currentHintNumber += 1
        }
    }
    
    private func nextRandomTaunt() -> String {
        let candidates = Self.retryTaunts.filter { $0 != lastTaunt }
        let selected = candidates.randomElement() ?? Self.retryTaunts[0]
        lastTaunt = selected
        return selected
    }

    // MARK: - Lifecycle

    func reset() {
        SpeechManager.shared.stop()
        speechDismissTask?.cancel()

        answerState = .none
        questionState = .inProgress
        remainingAttempts = 3
        currentHintNumber = 0
        showBubbleSpeech = false
        doodleSpeechText = ""
        animateDoodle = 0
        lastTaunt = nil

        failText = nextRandomTaunt()
        hintText = currentPuzzle.hint.first ?? ""

        // Cancels + re-prioritizes if the current first hint isn't ready,
        // otherwise only renders the next question's explanation + hints.
        PuzzleManager.shared.prepareSpeeches(for: currentPuzzle)
    }

    func goToNextPuzzle() {
        guard let nextPuzzle = PuzzleManager.shared.nextPuzzle(after: currentPuzzle.id) else {
            return
        }

        withAnimation(.easeInOut(duration: 0.3)) {
            self.currentPuzzle = nextPuzzle
            self.reset()
        }
        StreakManager.shared.checkDailyStreak()
    }
    
    private static func displayTime(for text: String) -> Double {
        let words = text.split(whereSeparator: \.isWhitespace).count
        return max(3.5, Double(words) * 0.35 + 2.0)
    }
    
}
