import Foundation
import UserNotifications

@MainActor
enum NotificationService {
    private static let center = UNUserNotificationCenter.current()

    static func requestAuthorizationIfNeeded() async -> Bool {
        let settings = await center.notificationSettings()

        switch settings.authorizationStatus {
        case .authorized, .provisional, .ephemeral:
            return true

        case .notDetermined:
            do {
                return try await center.requestAuthorization(
                    options: [.alert, .sound]
                )
            } catch {
                return false
            }

        case .denied:
            return false

        @unknown default:
            return false
        }
    }

    static func scheduleReminder(
        for pebble: Pebble
    ) async throws {
        guard
            pebble.reminderEnabled,
            let hour = pebble.reminderHour,
            let minute = pebble.reminderMinute
        else {
            return
        }

        let identifier = notificationIdentifier(for: pebble)

        center.removePendingNotificationRequests(
            withIdentifiers: [identifier]
        )

        let content = UNMutableNotificationContent()
        content.title = "Pebble"
        content.body = pebble.text
        content.sound = .default

        content.userInfo = [
            "pebbleID": pebble.id.uuidString
        ]

        var dateComponents = DateComponents()
        dateComponents.hour = hour
        dateComponents.minute = minute

        let trigger = UNCalendarNotificationTrigger(
            dateMatching: dateComponents,
            repeats: true
        )

        let request = UNNotificationRequest(
            identifier: identifier,
            content: content,
            trigger: trigger
        )

        try await center.add(request)
    }

    static func cancelReminder(
        for pebble: Pebble
    ) {
        let identifier = notificationIdentifier(for: pebble)

        center.removePendingNotificationRequests(
            withIdentifiers: [identifier]
        )

        center.removeDeliveredNotifications(
            withIdentifiers: [identifier]
        )
    }

    private static func notificationIdentifier(
        for pebble: Pebble
    ) -> String {
        "pebble.reminder.\(pebble.id.uuidString)"
    }
}
