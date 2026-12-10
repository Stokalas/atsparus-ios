import Foundation
import UserNotifications

@MainActor
enum LearningReminderScheduler {
    enum Authorization {
        case unknown
        case notDetermined
        case denied
        case allowed
    }

    private static let weekdays = 1...7

    static func authorization() async -> Authorization {
        let settings = await UNUserNotificationCenter.current().notificationSettings()
        switch settings.authorizationStatus {
        case .notDetermined: return .notDetermined
        case .denied: return .denied
        case .authorized, .provisional, .ephemeral: return .allowed
        @unknown default: return .unknown
        }
    }

    static func requestAuthorization() async throws {
        _ = try await UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound])
    }

    static func schedule() async throws {
        let center = UNUserNotificationCenter.current()
        for weekday in weekdays {
            try Task.checkCancellation()
            let content = UNMutableNotificationContent()
            content.title = LearningReminderMessages.title
            content.body = LearningReminderMessages.body(for: weekday)
            content.sound = .default

            let time = DateComponents(hour: 19, minute: 0, weekday: weekday)
            let trigger = UNCalendarNotificationTrigger(dateMatching: time, repeats: true)
            try await center.add(UNNotificationRequest(
                identifier: identifier(for: weekday),
                content: content,
                trigger: trigger
            ))
        }
    }

    static func cancel() {
        UNUserNotificationCenter.current()
            .removePendingNotificationRequests(withIdentifiers: weekdays.map { identifier(for: $0) })
    }

    private static func identifier(for weekday: Int) -> String {
        "learning-reminder.weekday.\(weekday)"
    }
}
