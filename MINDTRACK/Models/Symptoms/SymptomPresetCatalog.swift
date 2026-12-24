import Foundation

struct SymptomPreset: Identifiable, Hashable {
    let id: String
    let title: String
    let category: SymptomCategory
    let detail: String
}

enum SymptomPresetCatalog {
    static let all: [SymptomPreset] = [
        .init(id: "low-mood", title: "preset.low_mood", category: .mood, detail: "preset.low_mood_detail"),
        .init(id: "elevated-mood", title: "preset.elevated_mood", category: .mood, detail: "preset.elevated_mood_detail"),
        .init(id: "irritability", title: "preset.irritability", category: .mood, detail: "preset.irritability_detail"),
        .init(id: "worry", title: "preset.worry", category: .anxiety, detail: "preset.worry_detail"),
        .init(id: "panic-feeling", title: "preset.panic", category: .anxiety, detail: "preset.panic_detail"),
        .init(id: "rumination", title: "preset.rumination", category: .cognition, detail: "preset.rumination_detail"),
        .init(id: "concentration", title: "preset.concentration", category: .cognition, detail: "preset.concentration_detail"),
        .init(id: "racing-thoughts", title: "preset.racing_thoughts", category: .cognition, detail: "preset.racing_thoughts_detail"),
        .init(id: "sensory-sensitivity", title: "preset.sensory", category: .perception, detail: "preset.sensory_detail"),
        .init(id: "feeling-detached", title: "preset.detached", category: .perception, detail: "preset.detached_detail"),
        .init(id: "difficulty-falling-asleep", title: "preset.sleep_onset", category: .sleep, detail: "preset.sleep_onset_detail"),
        .init(id: "night-waking", title: "preset.night_waking", category: .sleep, detail: "preset.night_waking_detail"),
        .init(id: "fatigue", title: "preset.fatigue", category: .energy, detail: "preset.fatigue_detail"),
        .init(id: "restlessness", title: "preset.restlessness", category: .energy, detail: "preset.restlessness_detail"),
        .init(id: "headache", title: "preset.headache", category: .physical, detail: "preset.headache_detail"),
        .init(id: "muscle-tension", title: "preset.tension", category: .physical, detail: "preset.tension_detail"),
        .init(id: "social-withdrawal", title: "preset.withdrawal", category: .behavior, detail: "preset.withdrawal_detail"),
        .init(id: "task-avoidance", title: "preset.avoidance", category: .behavior, detail: "preset.avoidance_detail")
    ]
}
