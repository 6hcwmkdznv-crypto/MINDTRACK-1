import Foundation

struct Symptom: Identifiable, Codable, Hashable {
    var id: UUID = UUID()
    var name: String
    var category: SymptomCategory
    var details: String = ""
    var isCustom: Bool = false
    var isActive: Bool = true
    var createdAt: Date = .now
}

enum SymptomCategory: String, Codable, CaseIterable, Identifiable {
    case mood, anxiety, cognition, perception, sleep, energy, physical, behavior, other
    var id: String { rawValue }
    var title: String {
        switch self {
        case .mood: String(localized: "category.mood")
        case .anxiety: String(localized: "category.anxiety")
        case .cognition: String(localized: "category.cognition")
        case .perception: String(localized: "category.perception")
        case .sleep: String(localized: "category.sleep")
        case .energy: String(localized: "category.energy")
        case .physical: String(localized: "category.physical")
        case .behavior: String(localized: "category.behavior")
        case .other: String(localized: "category.other")
        }
    }
    var symbol: String {
        switch self {
        case .mood: "cloud.sun"; case .anxiety: "waveform.path"; case .cognition: "brain.head.profile"
        case .perception: "eye"; case .sleep: "moon.zzz"; case .energy: "bolt"
        case .physical: "heart"; case .behavior: "figure.walk"; case .other: "circle.grid.2x2"
        }
    }
}
