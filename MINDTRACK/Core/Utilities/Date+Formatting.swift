import Foundation

extension Date {
    var startOfDay: Date { Calendar.current.startOfDay(for: self) }
    var shortDate: String { formatted(date: .abbreviated, time: .omitted) }
    var shortTime: String { formatted(date: .omitted, time: .shortened) }
}
