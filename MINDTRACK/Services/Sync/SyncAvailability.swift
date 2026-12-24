import Foundation

/// Cloud sync is deliberately unavailable until a real authenticated backend,
/// explicit consent flow, conflict resolution and server security review exist.
enum SyncAvailability {
    static let isConfigured = false
    static let explanation = "Cloud sync is not configured in this build. Your records remain on this device."
}
