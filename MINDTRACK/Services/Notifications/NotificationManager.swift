import Foundation
import UserNotifications

final class NotificationManager {
    static let shared = NotificationManager()
    private let center = UNUserNotificationCenter.current()
    private init() {}

    func requestPermission() async throws -> Bool {
        try await center.requestAuthorization(options: [.alert, .sound, .badge])
    }

    func scheduleDailyCheckIn(hour: Int, minute: Int) async throws {
        guard try await requestPermission() else { throw NotificationError.permissionDenied }
        let content = UNMutableNotificationContent()
        content.title = NSLocalizedString("notification.checkin_title", comment: "")
        content.body = NSLocalizedString("notification.checkin_body", comment: "")
        content.sound = .default
        var components = DateComponents(); components.hour = hour; components.minute = minute
        let trigger = UNCalendarNotificationTrigger(dateMatching: components, repeats: true)
        try await center.add(UNNotificationRequest(identifier: "mindtrack.daily-checkin", content: content, trigger: trigger))
    }

    func scheduleMedicationReminders(medication: Medication) async throws {
        cancelMedicationReminder(medicationID: medication.id)
        guard medication.isActive, !medication.reminderTimes.isEmpty else { return }
        guard try await requestPermission() else { throw NotificationError.permissionDenied }
        for (index, time) in medication.reminderTimes.enumerated() {
            let parts = time.split(separator: ":").compactMap { Int($0) }
            guard parts.count == 2, (0...23).contains(parts[0]), (0...59).contains(parts[1]) else { continue }
            let content = UNMutableNotificationContent()
            content.title = NSLocalizedString("notification.medication_title", comment: "")
            content.body = "\(NSLocalizedString("notification.medication_body", comment: "")) · \(medication.name)"
            content.sound = .default
            var components = DateComponents(); components.hour = parts[0]; components.minute = parts[1]
            let trigger = UNCalendarNotificationTrigger(dateMatching: components, repeats: true)
            let identifier = "mindtrack.medication.\(medication.id.uuidString).\(index)"
            try await center.add(UNNotificationRequest(identifier: identifier, content: content, trigger: trigger))
        }
    }

    func scheduleMedicationReminder(medicationID: UUID, name: String, hour: Int, minute: Int) async throws {
        let medication = Medication(id: medicationID, name: name, reminderTimes: [String(format: "%02d:%02d", hour, minute)])
        try await scheduleMedicationReminders(medication: medication)
    }

    func cancelMedicationReminder(medicationID: UUID) {
        let prefix = "mindtrack.medication.\(medicationID.uuidString)"
        let identifiers = (0..<100).map { "\(prefix).\($0)" } + [prefix]
        center.removePendingNotificationRequests(withIdentifiers: identifiers)
    }

    func cancelDailyCheckIn() { center.removePendingNotificationRequests(withIdentifiers: ["mindtrack.daily-checkin"]) }
    func cancelAllAppNotifications() {
        center.getPendingNotificationRequests { requests in
            let ids = requests.map(\.identifier).filter { $0.hasPrefix("mindtrack.") }
            self.center.removePendingNotificationRequests(withIdentifiers: ids)
        }
    }
}

enum NotificationError: LocalizedError {
    case permissionDenied
    var errorDescription: String? { "Notification permission was not granted." }
}
