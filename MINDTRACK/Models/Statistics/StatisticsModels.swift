import Foundation

struct DailyMetric: Identifiable {
    var id: Date { date }
    let date: Date
    let value: Double
}

struct StatisticsSummary {
    let averageMood: Double?
    let averageAnxiety: Double?
    let checkInCount: Int
    let symptomEntryCount: Int
}
