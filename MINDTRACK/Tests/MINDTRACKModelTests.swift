import XCTest
@testable import MINDTRACK

final class MINDTRACKModelTests: XCTestCase {
    func testDailyCheckInAcceptsValidValues() throws {
        let item = DailyCheckIn(mood: 5, anxiety: 2, energy: 7, stress: 3, sleepHours: 8)
        XCTAssertNoThrow(try item.validate())
    }

    func testDailyCheckInRejectsOutOfRangeScore() {
        let item = DailyCheckIn(mood: 11, anxiety: 2, energy: 7, stress: 3, sleepHours: 8)
        XCTAssertThrowsError(try item.validate())
    }

    func testDailyCheckInRejectsInvalidSleepDuration() {
        let item = DailyCheckIn(mood: 5, anxiety: 2, energy: 7, stress: 3, sleepHours: 25)
        XCTAssertThrowsError(try item.validate())
    }

    func testLegacyAppDataMigratesMissingSchemaVersionAndCollections() throws {
        let legacy = #"{"profile":{"displayName":"","preferredLanguage":"system","createdAt":"2026-01-01T00:00:00Z"},"updatedAt":"2026-01-01T00:00:00Z"}"#.data(using: .utf8)!
        let decoded = try JSONDecoder.mindtrack.decode(AppData.self, from: legacy)
        XCTAssertEqual(decoded.schemaVersion, AppData.currentSchemaVersion)
        XCTAssertTrue(decoded.conditions.isEmpty)
        XCTAssertTrue(decoded.medications.isEmpty)
    }

    func testFutureSchemaIsRejected() throws {
        let future = #"{"schemaVersion":999}"#.data(using: .utf8)!
        XCTAssertThrowsError(try JSONDecoder.mindtrack.decode(AppData.self, from: future))
    }

    func testMedicationIntakePreservesMedicationReference() {
        let medicationID = UUID()
        let item = MedicationIntake(medicationID: medicationID, scheduledDate: .now, wasTaken: true)
        XCTAssertEqual(item.medicationID, medicationID)
        XCTAssertTrue(item.wasTaken)
    }
}
