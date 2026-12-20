//
//  AppLanguage.swift
//  MindCrack
//
//  Created by IHEB DEBBECH on 7/12/2026.
//

import Foundation

enum AppLanguage {
    case english
    case french

    static var current: AppLanguage {
        resolve(from: .current)
    }

    static var puzzleFileName: String {
        current.puzzleFileName
    }

    var puzzleFileName: String {
        switch self {
        case .english:
            return "puzzles_en"
        case .french:
            return "puzzles_fr"
        }
    }

    static func resolve(from locale: Locale) -> AppLanguage {
        print("languageee",Locale.current.language.languageCode?.identifier)
       return locale.language.languageCode == .french ? .french : .english
    }
}
