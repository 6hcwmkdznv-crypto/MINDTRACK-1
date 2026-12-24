import Foundation

struct Medication: Identifiable, Codable, Hashable {
    var id: UUID = UUID()
    var name: String
    var dosage: String = ""
    var instructions: String = ""
    var reminderTimes: [String] = []
    var isActive: Bool = true
    var createdAt: Date = .now
}

struct MedicationIntake: Identifiable, Codable, Hashable {
    var id: UUID = UUID()
    var medicationID: UUID
    var scheduledDate: Date
    var recordedAt: Date = .now
    var wasTaken: Bool
    var note: String = ""
}
