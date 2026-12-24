import SwiftUI

struct AddSymptomView: View {
    @EnvironmentObject private var store: AppDataStore
    @Environment(\.dismiss) private var dismiss
    @State private var name = ""
    @State private var details = ""
    @State private var category: SymptomCategory = .mood
    @State private var error: String?

    var body: some View {
        NavigationStack {
            Form {
                Section("symptoms.details") {
                    TextField("symptoms.name_placeholder", text: $name)
                    Picker("symptoms.category", selection: $category) { ForEach(SymptomCategory.allCases) { Text($0.title).tag($0) } }
                    TextField("symptoms.description_placeholder", text: $details, axis: .vertical).lineLimit(3...6)
                }
                if let error { Text(error).foregroundStyle(.red) }
            }
            .navigationTitle("symptoms.add_title")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("common.cancel") { dismiss() } }
                ToolbarItem(placement: .confirmationAction) { Button("common.save") { save() }.disabled(name.trimmingCharacters(in: .whitespaces).isEmpty) }
            }
        }
    }
    private func save() { do { try store.addSymptom(name: name, category: category, details: details); dismiss() } catch { self.error = error.localizedDescription } }
}
