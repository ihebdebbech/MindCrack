//
//  PuzzleQuestionModel.swift
//  MindCrack
//
//  Created by IHEB DEBBECH on 9/8/2026.
//

import Foundation
import SwiftUI

enum Difficulty:String,Codable {
    case easy
    case medium
    case hard
    var color: Color {
        switch self {
        case .easy:
            return .green
        case .medium:
            return .orange
        case .hard:
            return .red
            
        }
    }
    var xpReward: Int {
        switch self {
        case .easy: return 30
        case .medium: return 50
        case .hard: return 80
        }
    }
}
enum QuestionType:String,Codable {
    case textInput
    case multipleChoice
    case image
}


struct PuzzleDTO: Codable {
    let id: Int
    let category: String
    let title: String
    let difficulty: String
    let questionType: String
    let question: String
    let correctAnswer: String
    let hint: [String]
    let explanation: String
    let knownWrongAnswers: [String]
    let options: [String]?
}

struct PuzzleResponseDTO: Codable {
    let puzzles: [PuzzleDTO]
}

// Clean Domain Model used across your UI
struct Puzzle: Identifiable {
    let id: Int
    let category: Category
    let title: String
    let difficulty: Difficulty
    let questionType: QuestionType
    let question: String
    let correctAnswer: String
    let knownWrongAnswers: [String]
    let hint: [String]
    let explanation: String
    let options: [String]?
}
