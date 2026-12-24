import SwiftUI

struct MedicationsView: View {
    @EnvironmentObject private var store: AppDataStore
    @State private var showingAdd = false
    @State private var selected: Medication?

    var body: some View {
        NavigationStack {
            List {
                Section {
                    Text("medications.disclaimer").font(.caption).foregroundStyle(.secondary).padding(.vertical, 4)
                }
                Section("medications.active") {
                    if store.data.medications.filter(\.isActive).isEmpty {
                        ContentUnavailableView("medications.empty", systemImage: "pills", description: Text("medications.empty_detail"))
                    }
                    ForEach(store.data.medications.filter(\.isActive)) { medication in
                        Button { selected = medication } label: {
                            HStack(spacing: 12) {
                                Image(systemName: "pills.fill").foregroundStyle(AppColors.lavender).frame(width: 38, height: 38).background(AppColors.lavender.opacity(0.18), in: RoundedRectangle(cornerRadius: 12))
                                VStack(alignment: .leading, spacing: 3) { Text(medication.name).foregroundStyle(.primary); Text(medication.dosage.isEmpty ? "medications.no_dosage" : medication.dosage).font(.caption).foregroundStyle(.secondary) }
                                Spacer(); Image(systemName: "chevron.right").font(.caption).foregroundStyle(.tertiary)
                            }
                        }.buttonStyle(.plain)
                    }
                }
                Section("medications.recent_history") {
                    ForEach(store.data.medicationIntakes.sorted { $0.recordedAt > $1.recordedAt }.prefix(8)) { intake in
                        HStack {
                            Image(systemName: intake.wasTaken ? "checkmark.circle.fill" : "minus.circle").foregroundStyle(intake.wasTaken ? .green : .secondary)
                            VStack(alignment: .leading) { Text(store.data.medications.first(where: { $0.id == intake.medicationID })?.name ?? "medications.unknown"); Text(intake.recordedAt.formatted(date: .abbreviated, time: .shortened)).font(.caption).foregroundStyle(.secondary) }
                            Spacer(); Text(intake.wasTaken ? "medications.taken" : "medications.skipped").font(.caption).foregroundStyle(.secondary)
                        }
                    }
                }
                Section { Button { showingAdd = true } label: { Label("medications.add", systemImage: "plus.circle.fill") } }
            }
            .navigationTitle("tab.medications")
            .sheet(isPresented: $showingAdd) { AddMedicationView() }
            .sheet(item: $selected) { medication in MedicationDetailView(medication: medication) }
        }
    }
}

struct AddMedicationView: View {
    @EnvironmentObject private var store: AppDataStore
    @Environment(\.dismiss) private var dismiss
    @State private var name = ""
    @State private var dosage = ""
    @State private var instructions = ""
    @State private var reminderEnabled = false
    @State private var reminderTime = Calendar.current.date(from: DateComponents(hour: 20, minute: 0)) ?? .now
    @State private var error: String?
    @State private var savedMedication: Medication?
    var body: some View {
        NavigationStack {
            Form {
                Section("medications.details") {
                    TextField("medications.name_placeholder", text: $name)
                    TextField("medications.dosage_placeholder", text: $dosage)
                    TextField("medications.instructions_placeholder", text: $instructions, axis: .vertical).lineLimit(2...4)
                }
                Section("medications.reminder") {
                    Toggle("medications.reminder_enabled", isOn: $reminderEnabled)
                    if reminderEnabled {
                        DatePicker("medications.reminder_time", selection: $reminderTime, displayedComponents: .hourAndMinute)
                    }
                }
                Section { Text("medications.user_entered_only").font(.caption).foregroundStyle(.secondary) }
                if let error { Text(error).foregroundStyle(.red) }
            }
            .navigationTitle("medications.add_title")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("common.cancel") { dismiss() } }
                ToolbarItem(placement: .confirmationAction) { Button("common.save") { save() }.disabled(name.trimmingCharacters(in: .whitespaces).isEmpty) }
            }
        }
    }
    private func save() {
        let medication: Medication
        if let savedMedication {
            medication = savedMedication
        } else {
            let components = Calendar.current.dateComponents([.hour, .minute], from: reminderTime)
            let timeText = String(format: "%02d:%02d", components.hour ?? 20, components.minute ?? 0)
            medication = Medication(name: name, dosage: dosage, instructions: instructions, reminderTimes: reminderEnabled ? [timeText] : [])
            do { try store.addMedication(medication); savedMedication = medication }
            catch { self.error = error.localizedDescription; return }
        }

        guard reminderEnabled else { dismiss(); return }
        let components = Calendar.current.dateComponents([.hour, .minute], from: reminderTime)
        Task {
            do {
                try await NotificationManager.shared.scheduleMedicationReminder(
                    medicationID: medication.id,
                    name: medication.name,
                    hour: components.hour ?? 20,
                    minute: components.minute ?? 0
                )
                dismiss()
            } catch {
                self.error = error.localizedDescription
            }
        }
    }
}

struct MedicationDetailView: View {
    @EnvironmentObject private var store: AppDataStore
    @Environment(\.dismiss) private var dismiss
    let medication: Medication
    @State private var note = ""
    @State private var error: String?
    var body: some View {
        NavigationStack {
            Form {
                Section("medications.details") {
                    LabeledContent("medications.name", value: medication.name)
                    LabeledContent("medications.dosage", value: medication.dosage.isEmpty ? "—" : medication.dosage)
                    if !medication.instructions.isEmpty { Text(medication.instructions) }
                }
                Section("medications.intake_record") {
                    TextField("medications.note_optional", text: $note)
                    Button { record(true) } label: { Label("medications.mark_taken", systemImage: "checkmark.circle.fill") }.tint(.green)
                    Button { record(false) } label: { Label("medications.mark_skipped", systemImage: "minus.circle") }.tint(.secondary)
                }
                Section { Button("medications.archive", role: .destructive) { archive() } }
                if let error { Text(error).foregroundStyle(.red) }
            }
            .navigationTitle(medication.name).navigationBarTitleDisplayMode(.inline)
            .toolbar { ToolbarItem(placement: .confirmationAction) { Button("common.done") { dismiss() } } }
        }
    }
    private func archive() {
        do { try store.setMedicationActive(medication.id, active: false); NotificationManager.shared.cancelMedicationReminder(medicationID: medication.id); dismiss() }
        catch { self.error = error.localizedDescription }
    }
    private func record(_ taken: Bool) { do { try store.recordMedication(medication.id, taken: taken, note: note); dismiss() } catch { self.error = error.localizedDescription } }
}
