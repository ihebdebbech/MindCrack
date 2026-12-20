//
//  NextQuestionView.swift
//  MindCrack
//
//  Created by IHEB DEBBECH on 1/8/2026.
//
import SwiftUI



struct NextQuestionSection : View {
    var nextPuzzle: Puzzle = PuzzleManager.shared.currentResumePuzzle
    @State private var shouldNavigate = false
    var body: some View {
        VStack(spacing: 16) {
            Text(nextPuzzle.category.categoryName)
                .font(.system(size: 14, weight: .medium))
                .foregroundColor(.gray)
            
            Text(nextPuzzle.question)
                .font(.system(size: 20, weight: .semibold))
                .foregroundColor(.white)
                .multilineTextAlignment(.center)
                .lineSpacing(4)
            
            AppButton(title: "Continue", icon: "arrow.right", isLoading: false,isFullWidth: false, action: {
                shouldNavigate = true
            })
            
           
        }
        .padding(.vertical, 8)
        .navigationDestination(isPresented: $shouldNavigate) {
            PuzzleQuestionView(viewModel: PuzzleQuestionViewModel(currentPuzzle: nextPuzzle))
                }
    }
}

