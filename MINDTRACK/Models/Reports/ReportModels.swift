import Foundation

struct ReportPeriod: Identifiable, Hashable {
    let id: String
    let title: String
    let days: Int
    static let week = ReportPeriod(id: "week", title: "7 days", days: 7)
    static let month = ReportPeriod(id: "month", title: "30 days", days: 30)
    static let quarter = ReportPeriod(id: "quarter", title: "90 days", days: 90)
}
