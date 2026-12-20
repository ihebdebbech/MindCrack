//
//  CategoryQuestions.swift
//  MindCrack
//
//  Created by IHEB DEBBECH on 3/10/2026.
//

import SwiftUI

struct CategoryQuestionsListView: View {
    @State private var viewModel: CategoryQuestionsListViewModel

    // 2-column grid configuration with equal flexible width
    private let columns = [
        GridItem(.flexible(), spacing: 12),
        GridItem(.flexible(), spacing: 12)
    ]

    init(category: Category) {
        _viewModel = State(initialValue: CategoryQuestionsListViewModel(category: category))
    }

    var body: some View {
        ScrollView {
            LazyVGrid(columns: columns, spacing: 16) {
                ForEach(Array(viewModel.categoryPuzzles.enumerated()), id: \.element.id) { index, puzzle in
                    let isSolved = viewModel.puzzleManager.isSolved(puzzle.id)

                    QuestionCard(
                        question: puzzle.question,
                        leftGradientColor: Color(puzzle.category.categoryColor1),
                        rightGradientColor: Color(puzzle.category.categoryColor2),
                        isSolved: isSolved,
                        isImage: puzzle.questionType == .image,
                        fontSize: .system(size: 14, weight: .medium),
                        minHeight: 120,
                        maxHeight: 120,
                        lineLimit: 3,
                        padding: 12
                    )
                }
            }
            .padding(.horizontal, 16)
            .padding(.top, 16)
        }
        .background(Color.black.ignoresSafeArea())
        .navigationTitle(viewModel.category.categoryName.capitalized)
    }
}
