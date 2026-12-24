import Foundation

struct SelfQuestionnaire: Identifiable, Codable, Hashable {
    var id: UUID = UUID()
    var title: String
    var questions: [SelfQuestion] = []
    var createdAt: Date = .now
}

struct SelfQuestion: Identifiable, Codable, Hashable {
    var id: UUID = UUID()
    var prompt: String
    var kind: QuestionKind = .scale
    var options: [String] = []
}

enum QuestionKind: String, Codable, CaseIterable { case scale, text, choice }

struct QuestionnaireResult: Identifiable, Codable, Hashable {
    var id: UUID = UUID()
    var questionnaireID: UUID
    var date: Date = .now
    var answers: [String: String]
    var note: String = ""
}
