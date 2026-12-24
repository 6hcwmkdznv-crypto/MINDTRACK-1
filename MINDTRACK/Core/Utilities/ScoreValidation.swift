import Foundation

enum ScoreValidation {
    static func validate(_ value: Int) throws {
        guard (AppConfiguration.minimumScore...AppConfiguration.maximumScore).contains(value) else {
            throw ValidationError.scoreOutOfRange
        }
    }
    enum ValidationError: LocalizedError {
        case scoreOutOfRange
        var errorDescription: String? { "The value must be between 0 and 10." }
    }
}
