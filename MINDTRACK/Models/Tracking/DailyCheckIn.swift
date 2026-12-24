import Foundation

struct DailyCheckIn: Identifiable, Codable, Hashable {
    var id: UUID = UUID()
    var date: Date = .now
    var mood: Int = 5
    var anxiety: Int = 0
    var energy: Int = 5
    var stress: Int = 0
    var sleepHours: Double = 8
    var note: String = ""
    var updatedAt: Date = .now

    func validate() throws {
        for value in [mood, anxiety, energy, stress] { try ScoreValidation.validate(value) }
        guard (0...24).contains(sleepHours) else { throw TrackingError.invalidSleep }
    }
}

enum TrackingError: LocalizedError {
    case invalidSleep
    case invalidName
    case emptyName
    case duplicateName
    case missingItem
    var errorDescription: String? {
        switch self {
        case .invalidSleep: "Sleep duration must be between 0 and 24 hours."
        case .invalidName: "The name is too long."
        case .emptyName: "A name is required."
        case .duplicateName: "An item with this name already exists."
        case .missingItem: "The requested item could not be found."
        }
    }
}
