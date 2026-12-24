import Foundation

/// A user-entered condition or topic. This model does not imply that the app diagnosed it.
struct TrackedCondition: Identifiable, Codable, Hashable {
    enum Kind: String, Codable, CaseIterable { case clinicianProvided, personalObservation, custom }
    var id: UUID = UUID()
    var title: String
    var kind: Kind
    var sourceNote: String = ""
    var addedAt: Date = .now
}
