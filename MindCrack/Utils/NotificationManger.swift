//
//  NotificationManger.swift
//  MindCrack
//
//  Created by IHEB DEBBECH on 21/9/2026.
//

import Foundation
import UserNotifications

@MainActor
final class NotificationManager {
    static let shared = NotificationManager()

    private let dailyReminderBodies = [
        "Don't break your streak 🔥 Come solve today's puzzle.",
        "Your streak is waiting. One riddle keeps it alive.",
        "Think you can crack it today? 🧠 Your brain's waiting.",
        "A few minutes. One riddle. Let's see what you've got.",
        "Quick brain break? MindCrack's ready when you are.",
        "Still sharp? Prove it — open MindCrack.",
        "Others are already on today's riddle. Your turn 👀"
    ]

    /// Requests notification permissions from the user
    func requestAuthorization() async -> Bool {
        do {
            let options: UNAuthorizationOptions = [.alert, .sound, .badge]
            return try await UNUserNotificationCenter.current().requestAuthorization(options: options)
        } catch {
            print("Error requesting notification authorization: \(error.localizedDescription)")
            return false
        }
    }

    /// Schedules 60 single-shot notifications spaced 34 hours apart (~85 days),
    /// each picking randomly from `dailyReminderBodies`.
    func schedule60RandomReminders(intervalHours: Double = 33) async {
        let center = UNUserNotificationCenter.current()
        center.removeAllPendingNotificationRequests()

        let stepSeconds = intervalHours * 3600

        for index in 1...60 {
            let content = UNMutableNotificationContent()
            content.title = "Think you can crack it today?"
            content.body = dailyReminderBodies.randomElement() ?? "Your streak is waiting. One riddle keeps it alive."
            content.sound = .default

            let trigger = UNTimeIntervalNotificationTrigger(
                timeInterval: stepSeconds * Double(index),
                repeats: false
            )

            let request = UNNotificationRequest(
                identifier: "mindcrack_reminder_\(index)",
                content: content,
                trigger: trigger
            )

            try? await center.add(request)
        }
    }

    /// Triggers a one-off notification immediately (`delaySeconds <= 0`) or after `delaySeconds` (default: 30s).
    func triggerQuickNotification(
        title: String = "Think you can crack it today?",
        body: String? = nil,
        afterSeconds delaySeconds: TimeInterval = 30
    ) async {
        let content = UNMutableNotificationContent()
        content.title = title
        content.body = body ?? dailyReminderBodies.randomElement() ?? "Your streak is waiting. One riddle keeps it alive."
        content.sound = .default

        // nil trigger fires immediately; UNTimeIntervalNotificationTrigger requires >= 1s
        let trigger: UNNotificationTrigger? = delaySeconds > 0
            ? UNTimeIntervalNotificationTrigger(timeInterval: max(delaySeconds, 1), repeats: false)
            : nil

        let request = UNNotificationRequest(
            identifier: "mindcrack_instant_\(UUID().uuidString)",
            content: content,
            trigger: trigger
        )

        do {
            try await UNUserNotificationCenter.current().add(request)
        } catch {
            print("❌ Failed to trigger notification: \(error)")
        }
    }
}
