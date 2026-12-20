//
//  CategoryQuestionsListViewModel.swift
//  MindCrack
//
//  Created by IHEB DEBBECH on 3/10/2026.
//

import Foundation


@Observable
final class CategoryQuestionsListViewModel {
    let category: Category
     let puzzleManager: PuzzleManager

    init(category: Category, puzzleManager: PuzzleManager = .shared) {
        self.category = category
        self.puzzleManager = puzzleManager
    }

    /// All puzzles belonging to this category (computed dynamically)
    var categoryPuzzles: [Puzzle] {
        puzzleManager.puzzles.filter { $0.category.id == category.id }
    }

}
