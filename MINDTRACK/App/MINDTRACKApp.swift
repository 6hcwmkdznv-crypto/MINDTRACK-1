import SwiftUI

@main
struct MINDTRACKApp: App {
    @StateObject private var store = AppDataStore()
    @StateObject private var preferences = AppPreferences()

    var body: some Scene {
        WindowGroup {
            RootView()
                .environmentObject(store)
                .environmentObject(preferences)
                .tint(preferences.accentColor)
                .preferredColorScheme(preferences.colorScheme)
                .animation(.spring(response: 0.38, dampingFraction: 0.86), value: preferences.selectedTab)
                .task {
                    await restoreNotifications()
                }
        }
    }
    @MainActor
    private func restoreNotifications() async {
        let defaults = UserDefaults.standard
        if defaults.bool(forKey: "mindtrack.dailyReminder.enabled") {
            let hour = defaults.integer(forKey: "mindtrack.dailyReminder.hour")
            do { try await NotificationManager.shared.scheduleDailyCheckIn(hour: hour == 0 ? 20 : hour, minute: 0) } catch { /* The settings screen reports permission failures when changed. */ }
        }
        for medication in store.data.medications where medication.isActive && !medication.reminderTimes.isEmpty {
            do { try await NotificationManager.shared.scheduleMedicationReminders(medication: medication) } catch { /* No medication data is changed by a notification permission failure. */ }
        }
    }
}
