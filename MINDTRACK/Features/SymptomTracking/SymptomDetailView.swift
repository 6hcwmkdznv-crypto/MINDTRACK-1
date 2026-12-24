import SwiftUI

struct SymptomDetailView: View {
    @EnvironmentObject private var store: AppDataStore
    @Environment(\.dismiss) private var dismiss
    let symptom: Symptom
    @State private var intensity = 5.0
    @State private var note = ""
    @State private var error: String?

    private var entries: [SymptomEntry] { store.data.symptomEntries.filter { $0.symptomID == symptom.id }.sorted { $0.date > $1.date } }

    var body: some View {
        NavigationStack {
            List {
                Section {
                    Label(symptom.category.title, systemImage: symptom.category.symbol).foregroundStyle(.secondary)
                    if !symptom.details.isEmpty { Text(symptom.details) }
                }
                Section("symptoms.record_section") {
                    HStack { Text("symptoms.intensity"); Spacer(); Text("\(Int(intensity))/10").font(.headline.monospacedDigit()) }
                    Slider(value: $intensity, in: 0...10, step: 1)
                    TextField("symptoms.note_placeholder", text: $note, axis: .vertical).lineLimit(2...5)
                    Button { saveEntry() } label: { Label("symptoms.save_record", systemImage: "plus.circle.fill") }
                }
                if let error { Text(error).foregroundStyle(.red) }
                Section("symptoms.history") {
                    if entries.isEmpty { Text("symptoms.no_records").foregroundStyle(.secondary) }
                    ForEach(entries) { entry in
                        HStack {
                            VStack(alignment: .leading) { Text(entry.date.formatted(date: .abbreviated, time: .shortened)); if !entry.note.isEmpty { Text(entry.note).font(.caption).foregroundStyle(.secondary) } }
                            Spacer(); Text("\(entry.intensity)/10").font(.headline.monospacedDigit())
                        }
                    }
                }
            }
            .navigationTitle(symptom.name).navigationBarTitleDisplayMode(.inline)
            .toolbar { ToolbarItem(placement: .confirmationAction) { Button("common.done") { dismiss() } } }
        }
    }
    private func saveEntry() { do { try store.addSymptomEntry(symptomID: symptom.id, intensity: Int(intensity), note: note); note = ""; error = nil } catch { self.error = error.localizedDescription } }
}
