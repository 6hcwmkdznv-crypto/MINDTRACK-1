import SwiftUI

struct ProfileView: View {
    @EnvironmentObject private var store: AppDataStore
    @State private var name = ""
    @State private var error: String?
    var body: some View {
        Form {
            Section("profile.personal") {
                TextField("profile.name", text: $name)
                    .onAppear { name = store.data.profile.displayName }
                    .onSubmit { save() }
                Button("common.save") { save() }
                if let error { Text(error).foregroundStyle(.red).font(.caption) }
            }
            Section("profile.data") {
                LabeledContent("profile.symptoms", value: "\(store.data.symptoms.count)")
                LabeledContent("profile.entries", value: "\(store.data.symptomEntries.count)")
                LabeledContent("profile.checkins", value: "\(store.data.checkIns.count)")
            }
        }.navigationTitle("profile.title")
    }
    private func save() {
        // Profile updates are persisted through the store's dedicated operation.
        do { try store.updateProfileName(name); error = nil } catch { self.error = error.localizedDescription }
    }
}
