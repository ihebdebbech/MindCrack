//
//  LevelManager.swift
//  MindCrack
//
//  Created by IHEB DEBBECH on 4/8/2026.
//

import SwiftUI
import Observation

// Keys for UserDefaults
 enum Keys {
    static let userLevel = "user_level"
    static let solvedQuestionIDs = "solved_question_ids"
    static let userXP = "user_xp"
}

@Observable
final class LevelManager {
    // Shared instance for global app usage
    static let shared = LevelManager()
    
    private let defaults = UserDefaults.standard
    
   
    
    // MARK: - Persistent Properties
    
    /// The user's current level (defaults to 1)
    var userXP: Int {
        didSet {
            defaults.set(userXP, forKey: Keys.userXP)
        }
    }
    
    /// Set of solved question IDs
//    var solvedQuestionIDs: Set<Int> {
//        get {
//            guard let data = defaults.data(forKey: Keys.solvedQuestionIDs),
//                  let set = try? JSONDecoder().decode(Set<Int>.self, from: data) else {
//                return []
//            }
//            return set
//        }
//        set {
//            if let encoded = try? JSONEncoder().encode(newValue) {
//                defaults.set(encoded, forKey: Keys.solvedQuestionIDs)
//            }
//        }
//    }
    
    /// Accumulated total Experience Points (XP)
    var userLevel: Int {
            didSet {
                defaults.set(userLevel, forKey: Keys.userLevel)
            }
        }
        
       
        
        // MARK: - Initializer
        
        private init() {
            let savedLevel = defaults.integer(forKey: Keys.userLevel)
            self.userLevel = savedLevel == 0 ? 1 : savedLevel
            self.userXP = defaults.integer(forKey: Keys.userXP)
        }
    
    // MARK: - XP & Level Mechanics
    
    /// Returns the total XP required to complete a specific level.
    /// Level 1 = 150, Level 2 = 250, Level 3 = 350, etc.
    func xpRequired(forLevel level: Int) -> Int {
        return 150 + (max(1, level) - 1) * 100
    }
    
    /// Cumulative XP needed from Level 1 up to reaching a specific level target
    private func cumulativeXPRequired(toReachLevel targetLevel: Int) -> Int {
        guard targetLevel > 1 else { return 0 }
        return (1..<targetLevel).reduce(0) { total, level in
            total + xpRequired(forLevel: level)
        }
    }
    
    /// Progress within the current level (0.0 to 1.0 for ProgressViews)
    var levelProgress: Double {
        let xpAtCurrentLevelStart = cumulativeXPRequired(toReachLevel: userLevel)
        let xpInCurrentLevel = userXP - xpAtCurrentLevelStart
        let requiredForCurrentLevel = xpRequired(forLevel: userLevel)
        
        return min(max(Double(xpInCurrentLevel) / Double(requiredForCurrentLevel), 0.0), 1.0)
    }
    
    /// Remaining XP required to hit the next level
    var xpUntilNextLevel: Int {
        let xpAtNextLevel = cumulativeXPRequired(toReachLevel: userLevel + 1)
        return max(0, xpAtNextLevel - userXP)
    }
    
    // MARK: - Public Actions
        
        /// Adds XP based on riddle difficulty and updates level.
        /// - Parameter difficulty: The difficulty level of the solved puzzle.
        /// - Returns: `true` if this addition triggered a level-up.
        @discardableResult
        func addXP(for difficulty: Difficulty) -> Bool {
            addXP(amount: difficulty.xpReward)
        }
        
        /// Directly adds a custom amount of XP and updates level.
        /// - Parameter amount: The amount of XP to add.
        /// - Returns: `true` if this addition triggered a level-up.
        @discardableResult
        func addXP(amount: Int) -> Bool {
            guard amount > 0 else { return false }
            
            userXP += amount
            
            let previousLevel = userLevel
            var calculatedLevel = previousLevel
            
            // Evaluate level progression (handles potential multi-level ups)
            while userXP >= cumulativeXPRequired(toReachLevel: calculatedLevel + 1) {
                calculatedLevel += 1
            }
            
            if calculatedLevel > previousLevel {
                userLevel = calculatedLevel
                return true // Triggered level up!
            }
            
            return false
        }
    
    // MARK: - Public Actions
    
    /// Check if a specific question is solved
    
    /// Resets all progress (Useful for testing/debugging)
    func resetProgress() {
        defaults.removeObject(forKey: Keys.userLevel)
        defaults.removeObject(forKey: Keys.solvedQuestionIDs)
        defaults.removeObject(forKey: Keys.userXP)
    }
}
