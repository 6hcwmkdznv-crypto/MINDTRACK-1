import SwiftUI

struct SettingsView: View {
    @EnvironmentObject private var preferences: AppPreferences
    @EnvironmentObject private var store: AppDataStore
    @AppStorage("mindtrack.dailyReminder.enabled") private var reminderEnabled = false
    @AppStorage("mindtrack.dailyReminder.hour") private var storedReminderHour = 20
    @State private var showingDeleteConfirmation = false
    @State private var showingProfile = false
    @State private var feedback: String?

    private let accents: [(String, Color, String)] = [
        ("lavender", AppColors.lavender, "settings.lavender"),
        ("plum", Color(red: 0.76, green: 0.61, blue: 0.76), "settings.plum"),
        ("blue", AppColors.blue, "settings.blue"),
        ("sage", AppColors.sage, "settings.sage"),
        ("peach", AppColors.peach, "settings.peach")
    ]

    var body: some View {
        Form {
            Section("settings.appearance") {
                Picker("settings.theme", selection: Binding(get: { preferences.theme }, set: { preferences.theme = $0 })) {
                    ForEach(AppTheme.allCases) { Text($0.title).tag($0) }
                }
                VStack(alignment: .leading, spacing: 12) {
                    Text("settings.accent")
                    HStack(spacing: 15) {
                        ForEach(accents, id: \.0) { item in
                            Button { withAnimation(.spring(response: 0.35)) { preferences.setAccent(item.0) } } label: {
                                Circle().fill(item.1).frame(width: 34, height: 34)
                                    .overlay(Circle().stroke(.primary.opacity(preferences.accentName == item.0 ? 0.8 : 0), lineWidth: 2).padding(-4))
                                    .overlay { if preferences.accentName == item.0 { Image(systemName: "checkmark").font(.caption.bold()).foregroundStyle(.white) } }
                            }.buttonStyle(.plain).accessibilityLabel(LocalizedStringKey(item.2))
                        }
                    }.padding(.vertical, 4)
                }
            }
            Section("settings.reminders") {
                Toggle("settings.daily_reminder", isOn: $reminderEnabled)
                    .onChange(of: reminderEnabled) { _, enabled in Task { await updateReminder(enabled) } }
                if reminderEnabled {
                    HStack { Text("settings.reminder_hour"); Spacer(); Text(timeLabel).monospacedDigit() }
                    Slider(value: Binding(get: { Double(storedReminderHour) }, set: { storedReminderHour = Int($0) }), in: 6...23, step: 1).onChange(of: storedReminderHour) { _, _ in Task { await updateReminder(true) } }
                }
            }
            Section("settings.account") {
                NavigationLink { ProfileView() } label: { Label("settings.profile", systemImage: "person.crop.circle") }
                NavigationLink { ConditionsView() } label: { Label("conditions.title", systemImage: "square.stack.3d.up") }
                HStack { Label("settings.cloud_sync", systemImage: "icloud"); Spacer(); Text("settings.not_configured").font(.caption).foregroundStyle(.secondary) }
                Text(SyncAvailability.explanation).font(.caption).foregroundStyle(.secondary)
            }
            Section("settings.privacy") {
                Label("settings.encryption", systemImage: "lock.shield.fill").foregroundStyle(.green)
                Text("settings.encryption_detail").font(.caption).foregroundStyle(.secondary)
                Button("settings.delete_all", role: .destructive) { showingDeleteConfirmation = true }
            }
            Section("settings.about") {
                LabeledContent("settings.version", value: Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "1.0")
                NavigationLink("settings.about_app") { AboutView() }
            }
            if let feedback { Section { Text(feedback).foregroundStyle(.secondary) } }
        }
        .navigationTitle("settings.title")
        .confirmationDialog("settings.delete_confirmation", isPresented: $showingDeleteConfirmation, titleVisibility: .visible) {
            Button("settings.delete_confirm", role: .destructive) { deleteData() }
            Button("common.cancel", role: .cancel) {}
        } message: { Text("settings.delete_warning") }
    }

    private var timeLabel: String { String(format: "%02d:00", storedReminderHour) }
    private func updateReminder(_ enabled: Bool) async {
        if enabled {
            do { try await NotificationManager.shared.scheduleDailyCheckIn(hour: storedReminderHour, minute: 0); feedback = NSLocalizedString("settings.reminder_saved", comment: "") }
            catch { reminderEnabled = false; feedback = error.localizedDescription }
        } else { NotificationManager.shared.cancelDailyCheckIn() }
    }
    private func deleteData() {
        do { try store.deleteAllData(); feedback = NSLocalizedString("settings.data_deleted", comment: "") }
        catch { feedback = error.localizedDescription }
    }
}

private struct AboutView: View {
    var body: some View {
        List {
            Section { Text("about.description").font(.body) }
            Section("about.boundaries") { Text("about.not_diagnostic"); Text("about.no_treatment"); Text("about.clinician") }
            Section("about.privacy") { Text("about.local_encryption"); Text("about.no_server") }
        }.navigationTitle("settings.about_app")
    }
}
