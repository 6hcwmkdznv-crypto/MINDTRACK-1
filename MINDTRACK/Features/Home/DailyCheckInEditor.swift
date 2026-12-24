import SwiftUI

struct DailyCheckInEditor: View {
    @EnvironmentObject private var store: AppDataStore
    @Environment(\.dismiss) private var dismiss
    @State private var mood = 5.0
    @State private var anxiety = 3.0
    @State private var energy = 5.0
    @State private var stress = 3.0
    @State private var sleep = 8.0
    @State private var note = ""
    @State private var error: String?

    var body: some View {
        NavigationStack {
            Form {
                Section("checkin.section_state") {
                    ScoreSlider(title: "checkin.mood", value: $mood, low: "checkin.low_mood", high: "checkin.high_mood")
                    ScoreSlider(title: "checkin.anxiety", value: $anxiety, low: "checkin.low", high: "checkin.high")
                    ScoreSlider(title: "checkin.energy", value: $energy, low: "checkin.low", high: "checkin.high")
                    ScoreSlider(title: "checkin.stress", value: $stress, low: "checkin.low", high: "checkin.high")
                }
                Section("checkin.sleep") {
                    HStack { Text("checkin.sleep_hours"); Spacer(); Text(sleep, format: .number.precision(.fractionLength(1))) + Text(" h") }
                    Slider(value: $sleep, in: 0...16, step: 0.5)
                }
                Section("checkin.note") { TextEditor(text: $note).frame(minHeight: 90) }
                if let error { Section { Text(error).foregroundStyle(.red) } }
            }
            .navigationTitle("checkin.title")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("common.cancel") { dismiss() } }
                ToolbarItem(placement: .confirmationAction) { Button("common.save") { save() }.fontWeight(.semibold) }
            }
        }
    }

    private func save() {
        let entry = DailyCheckIn(mood: Int(mood), anxiety: Int(anxiety), energy: Int(energy), stress: Int(stress), sleepHours: sleep, note: note)
        do { try store.saveCheckIn(entry); dismiss() }
        catch { self.error = error.localizedDescription }
    }
}

struct ScoreSlider: View {
    let title: LocalizedStringKey
    @Binding var value: Double
    let low: LocalizedStringKey
    let high: LocalizedStringKey
    var body: some View {
        VStack(alignment: .leading, spacing: 7) {
            HStack { Text(title); Spacer(); Text("\(Int(value))/10").font(.headline.monospacedDigit()).contentTransition(.numericText()) }
            Slider(value: $value, in: 0...10, step: 1)
            HStack { Text(low); Spacer(); Text(high) }.font(.caption2).foregroundStyle(.secondary)
        }.padding(.vertical, 4)
    }
}
