//
//  MindCrackApp.swift
//  MindCrack
//
//  Created by IHEB DEBBECH on 1/5/2026.
//

import SwiftUI
import UserNotifications

@main
struct MindCrackApp: App {
    private var puzzleManager = PuzzleManager.shared

    var body: some Scene {
        WindowGroup {
            Group {
                if puzzleManager.isLoaded {
                    NavigationStack {
                        HomeView()
                    }
                    .overlay(alignment: .top) {
                        if StreakManager.shared.showStreakBanner {
                            StreakBannerView(streakCount: StreakManager.shared.currentStreak)
                                .transition(
                                    .asymmetric(
                                        insertion: .move(edge: .top).combined(with: .opacity),
                                        removal: .move(edge: .top).combined(with: .opacity)
                                    )
                                )
                        }
                    }
                } else {
                    SplashView()
                }
            }
            .animation(.easeOut(duration: 0.25), value: puzzleManager.isLoaded)
            .task {
                let center = UNUserNotificationCenter.current()
                let settings = await center.notificationSettings()
                if settings.authorizationStatus == .notDetermined {
                    let granted = await NotificationManager.shared.requestAuthorization()
                    if granted {
                        await NotificationManager.shared.schedule60RandomReminders()
                    }
                }
            }
            .scrollDismissesKeyboard(.immediately)
        }
    }
}
