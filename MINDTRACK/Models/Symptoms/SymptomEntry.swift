import Foundation

struct SymptomEntry: Identifiable, Codable, Hashable {
    var id: UUID = UUID()
    var symptomID: UUID
    var date: Date = .now
    var intensity: Int
    var note: String = ""
    var durationMinutes: Int? = nil
}
