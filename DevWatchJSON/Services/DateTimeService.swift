import Foundation

struct DateTimeService: DateTimeProviding, Sendable {
    func now() -> Date {
        Date()
    }

    func formattedDate(from date: Date) -> String {
        StatusFormatting.dateString(from: date, calendar: .current)
    }

    func formattedTime(from date: Date) -> String {
        StatusFormatting.timeString(from: date, calendar: .current)
    }
}
