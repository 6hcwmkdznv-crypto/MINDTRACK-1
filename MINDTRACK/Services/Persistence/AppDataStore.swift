import Foundation
import Combine

struct AppData: Codable {
    static let currentSchemaVersion = 2
    var schemaVersion = currentSchemaVersion
    var profile = UserProfile()
    var conditions: [TrackedCondition] = []
    var symptoms: [Symptom] = []
    var symptomEntries: [SymptomEntry] = []
    var checkIns: [DailyCheckIn] = []
    var medications: [Medication] = []
    var medicationIntakes: [MedicationIntake] = []
    var questionnaires: [SelfQuestionnaire] = []
    var questionnaireResults: [QuestionnaireResult] = []
    var updatedAt = Date()

    enum CodingKeys: String, CodingKey {
        case schemaVersion, profile, conditions, symptoms, symptomEntries, checkIns
        case medications, medicationIntakes, questionnaires, questionnaireResults, updatedAt
    }

    init() {}

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        let version = try c.decodeIfPresent(Int.self, forKey: .schemaVersion) ?? 1
        guard version <= Self.currentSchemaVersion else { throw StoreError.unsupportedSchema(version) }
        schemaVersion = Self.currentSchemaVersion
        profile = try c.decodeIfPresent(UserProfile.self, forKey: .profile) ?? UserProfile()
        conditions = try c.decodeIfPresent([TrackedCondition].self, forKey: .conditions) ?? []
        symptoms = try c.decodeIfPresent([Symptom].self, forKey: .symptoms) ?? []
        symptomEntries = try c.decodeIfPresent([SymptomEntry].self, forKey: .symptomEntries) ?? []
        checkIns = try c.decodeIfPresent([DailyCheckIn].self, forKey: .checkIns) ?? []
        medications = try c.decodeIfPresent([Medication].self, forKey: .medications) ?? []
        medicationIntakes = try c.decodeIfPresent([MedicationIntake].self, forKey: .medicationIntakes) ?? []
        questionnaires = try c.decodeIfPresent([SelfQuestionnaire].self, forKey: .questionnaires) ?? []
        questionnaireResults = try c.decodeIfPresent([QuestionnaireResult].self, forKey: .questionnaireResults) ?? []
        updatedAt = try c.decodeIfPresent(Date.self, forKey: .updatedAt) ?? .now
    }
}

@MainActor
final class AppDataStore: ObservableObject {
    @Published private(set) var data = AppData()
    @Published var storageError: String?
    @Published var isLoaded = false
    private let storage = EncryptedStore()

    init() { load() }

    func load() {
        do {
            if let saved = try storage.load(AppData.self) {
                data = saved
                // Persist the migrated current schema immediately; if this fails, keep data read-only.
                try storage.save(saved)
            }
            storageError = nil
        } catch { storageError = error.localizedDescription }
        isLoaded = true
    }

    private func commit(_ mutation: (inout AppData) throws -> Void) throws {
        guard storageError == nil else { throw StoreError.storageLocked }
        var candidate = data
        try mutation(&candidate)
        candidate.schemaVersion = AppData.currentSchemaVersion
        candidate.updatedAt = .now
        try storage.save(candidate)
        data = candidate
        storageError = nil
    }

    func addCondition(_ condition: TrackedCondition) throws {
        let title = condition.title.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !title.isEmpty else { throw TrackingError.emptyName }
        guard !data.conditions.contains(where: { $0.title.localizedCaseInsensitiveCompare(title) == .orderedSame }) else { throw TrackingError.duplicateName }
        var clean = condition; clean.title = title
        try commit { $0.conditions.append(clean) }
    }
    func deleteCondition(_ id: UUID) throws { try commit { $0.conditions.removeAll { $0.id == id } } }

    func addSymptom(name: String, category: SymptomCategory, details: String = "") throws {
        let clean = name.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !clean.isEmpty else { throw TrackingError.emptyName }
        guard !data.symptoms.contains(where: { $0.name.localizedCaseInsensitiveCompare(clean) == .orderedSame }) else { throw TrackingError.duplicateName }
        try commit { $0.symptoms.append(Symptom(name: clean, category: category, details: details, isCustom: true)) }
    }
    func addSymptomEntry(symptomID: UUID, intensity: Int, note: String) throws {
        try ScoreValidation.validate(intensity)
        guard data.symptoms.contains(where: { $0.id == symptomID }) else { throw TrackingError.missingItem }
        try commit { $0.symptomEntries.append(SymptomEntry(symptomID: symptomID, intensity: intensity, note: note)) }
    }
    func deleteSymptom(_ id: UUID) throws {
        try commit { $0.symptoms.removeAll { $0.id == id }; $0.symptomEntries.removeAll { $0.symptomID == id } }
    }
    func saveCheckIn(_ checkIn: DailyCheckIn) throws {
        try checkIn.validate()
        try commit { value in
            if let index = value.checkIns.firstIndex(where: { Calendar.current.isDate($0.date, inSameDayAs: checkIn.date) }) {
                var updated = checkIn; updated.id = value.checkIns[index].id; value.checkIns[index] = updated
            } else { value.checkIns.append(checkIn) }
        }
    }
    func addMedication(_ medication: Medication) throws {
        guard !medication.name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else { throw TrackingError.emptyName }
        guard !data.medications.contains(where: { $0.name.localizedCaseInsensitiveCompare(medication.name) == .orderedSame && $0.isActive }) else { throw TrackingError.duplicateName }
        try commit { $0.medications.append(medication) }
    }
    func setMedicationActive(_ id: UUID, active: Bool) throws {
        try commit { value in
            guard let index = value.medications.firstIndex(where: { $0.id == id }) else { throw TrackingError.missingItem }
            value.medications[index].isActive = active
        }
    }
    func recordMedication(_ id: UUID, taken: Bool, note: String = "") throws {
        guard data.medications.contains(where: { $0.id == id }) else { throw TrackingError.missingItem }
        try commit { $0.medicationIntakes.append(MedicationIntake(medicationID: id, scheduledDate: .now, wasTaken: taken, note: note)) }
    }
    func addQuestionnaire(_ questionnaire: SelfQuestionnaire) throws {
        guard !questionnaire.title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else { throw TrackingError.emptyName }
        guard !questionnaire.questions.isEmpty else { throw QuestionnaireError.noQuestions }
        try commit { $0.questionnaires.append(questionnaire) }
    }
    func saveQuestionnaireResult(_ result: QuestionnaireResult) throws {
        guard data.questionnaires.contains(where: { $0.id == result.questionnaireID }) else { throw TrackingError.missingItem }
        try commit { $0.questionnaireResults.append(result) }
    }
    func deleteAllData() throws {
        try storage.eraseAll()
        NotificationManager.shared.cancelAllAppNotifications()
        UserDefaults.standard.set(false, forKey: "mindtrack.dailyReminder.enabled")
        data = AppData(); storageError = nil
    }
    var summary: StatisticsSummary {
        let cutoff = Calendar.current.date(byAdding: .day, value: -30, to: .now) ?? .distantPast
        let recent = data.checkIns.filter { $0.date >= cutoff }
        let moods = recent.map { Double($0.mood) }; let anxieties = recent.map { Double($0.anxiety) }
        return StatisticsSummary(averageMood: moods.isEmpty ? nil : moods.reduce(0, +) / Double(moods.count),
                                 averageAnxiety: anxieties.isEmpty ? nil : anxieties.reduce(0, +) / Double(anxieties.count),
                                 checkInCount: recent.count,
                                 symptomEntryCount: data.symptomEntries.filter { $0.date >= cutoff }.count)
    }
    func updateProfileName(_ name: String) throws {
        let clean = name.trimmingCharacters(in: .whitespacesAndNewlines)
        guard clean.count <= 80 else { throw TrackingError.invalidName }
        try commit { $0.profile.displayName = clean }
    }
}

enum QuestionnaireError: LocalizedError {
    case noQuestions
    var errorDescription: String? { "Add at least one question." }
}
