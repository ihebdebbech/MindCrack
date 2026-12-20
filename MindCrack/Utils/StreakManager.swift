//
//  StreakManager.swift
//  MindCrack
//
//  Created by IHEB DEBBECH on 10/8/2026.
//

import Foundation
import SwiftUI
@Observable
final class StreakManager {
    static let shared = StreakManager()
    let fakeDate = DateComponents(calendar: .current, year: 2026, month: 5, day: 15).date!
    private let streakCountKey = "userStreakCount"
    private let lastLoginKey = "lastLoginKey"
    var showStreakBanner = false

    private var today: Date {
            Calendar.current.startOfDay(for: Date())
        }
    private var lastLoginDate: Date? {
            get { UserDefaults.standard.object(forKey: lastLoginKey) as? Date }
            set { UserDefaults.standard.set(newValue, forKey: lastLoginKey) }
        }
    var currentStreak: Int {
        didSet {
            UserDefaults.standard.set(currentStreak, forKey: streakCountKey)
        }
    }
    
    private init() {
//        UserDefaults.standard.set(fakeDate, forKey: lastLoginKey)
        self.currentStreak = UserDefaults.standard.integer(forKey: streakCountKey)
        validateStreakOnLaunch()
    }
    
    // Increments streak count
    func incrementStreak() {
        currentStreak += 1
    }
    
    // Resets streak count (e.g., if a daily streak is broken)
    func resetStreak() {
        currentStreak = 0
    }
    func validateStreakOnLaunch() {
            guard let lastDate = lastLoginDate else { return }
            
            let lastLoginDay = Calendar.current.startOfDay(for: lastDate)
            let components = Calendar.current.dateComponents([.day], from: lastLoginDay, to: today)
            
            if let daysDifference = components.day, daysDifference > 1 {
                // User missed 1 or more full days: reset streak silently on launch
                resetStreak()
            }
        }
    func checkDailyStreak() {
        guard let lastDate = lastLoginDate else {
                    // First time completing a question ever
                    currentStreak = 1
                    lastLoginDate = today
                    return 
                }
        let lastLoginDay = Calendar.current.startOfDay(for: lastDate)
        let components = Calendar.current.dateComponents([.day], from: lastLoginDay, to: today)
            guard let daysDifference = components.day else { return }
            
            switch daysDifference {
            case 0:
                // Same day: Do nothing, streak remains intact
                break
                
            case 1:
                // Consecutive day: Increment streak!
                currentStreak += 1
                lastLoginDate = today
                triggerStreakAnimation()
                
            default:
                // Missed 1 or more days: Reset streak to 1
                currentStreak = 1
                lastLoginDate = today
                triggerStreakAnimation()

            }

        }
    func triggerStreakAnimation() {
        Task {
        // 1. Show banner with animation
        try? await Task.sleep(nanoseconds: 600_000_000)
        withAnimation(.spring(response: 0.5, dampingFraction: 0.6)) {
            showStreakBanner = true
        }
        
        // 2. Automatically hide after 2.5 seconds
      
            try? await Task.sleep(nanoseconds: 2_500_000_000) // 2.5 seconds
            withAnimation(.easeOut(duration: 0.3)) {
                showStreakBanner = false
            }
        }
    }
}
