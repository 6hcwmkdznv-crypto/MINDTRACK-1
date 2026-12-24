import SwiftUI

struct ConditionsView: View {
    @EnvironmentObject private var store: AppDataStore
    @State private var title = ""
    @State private var kind: TrackedCondition.Kind = .personalObservation
    @State private var note = ""
    @State private var showingAdd = false
    @State private var error: String?
    var body: some View {
        List {
            Section { Text("conditions.disclaimer").font(.caption).foregroundStyle(.secondary) }
            Section("conditions.list") {
                if store.data.conditions.isEmpty { ContentUnavailableView("conditions.empty", systemImage: "square.stack.3d.up", description: Text("conditions.empty_detail")) }
                ForEach(store.data.conditions) { item in
                    VStack(alignment: .leading, spacing: 4) {
                        Text(item.title)
                        Text(kindTitle(item.kind)).font(.caption).foregroundStyle(.secondary)
                        if !item.sourceNote.isEmpty { Text(item.sourceNote).font(.caption).foregroundStyle(.secondary) }
                    }
                }.onDelete { offsets in for index in offsets { do { try store.deleteCondition(store.data.conditions[index].id); error = nil } catch { self.error = error.localizedDescription } } }
            }
            if let error { Section { Text(error).foregroundStyle(.red) } }
            Section { Button { showingAdd = true } label: { Label("conditions.add", systemImage: "plus") } }
        }
        .navigationTitle("conditions.title")
        .sheet(isPresented: $showingAdd) {
            NavigationStack {
                Form {
                    TextField("conditions.name", text: $title)
                    Picker("conditions.kind", selection: $kind) {
                        Text("conditions.personal").tag(TrackedCondition.Kind.personalObservation)
                        Text("conditions.professional").tag(TrackedCondition.Kind.clinicianProvided)
                        Text("conditions.custom").tag(TrackedCondition.Kind.custom)
                    }
                    TextField("conditions.note", text: $note, axis: .vertical)
                    if let error { Text(error).foregroundStyle(.red) }
                }
                .navigationTitle("conditions.add")
                .toolbar {
                    ToolbarItem(placement: .cancellationAction) { Button("common.cancel") { showingAdd = false } }
                    ToolbarItem(placement: .confirmationAction) {
                        Button("common.save") {
                            do { try store.addCondition(TrackedCondition(title: title, kind: kind, sourceNote: note)); showingAdd = false }
                            catch { self.error = error.localizedDescription }
                        }.disabled(title.trimmingCharacters(in: .whitespaces).isEmpty)
                    }
                }
            }
        }
    }
    private func kindTitle(_ kind: TrackedCondition.Kind) -> String {
        switch kind { case .clinicianProvided: String(localized: "conditions.professional"); case .personalObservation: String(localized: "conditions.personal"); case .custom: String(localized: "conditions.custom") }
    }
}
