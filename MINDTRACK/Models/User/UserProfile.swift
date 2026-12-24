import Foundation

struct UserProfile: Codable, Hashable {
    var displayName: String = ""
    var preferredLanguage: String = "system"
    var createdAt: Date = .now
}
