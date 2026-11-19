import Foundation

public struct DateTimeService: DateTimeProviding, Sendable {
    public init() {}

    public func now() -> Date {
        Date()
    }

    public func formattedDate(from date: Date) -> String {
        StatusFormatting.dateString(from: date, calendar: .current)
    }

    public func formattedTime(from date: Date) -> String {
        StatusFormatting.timeString(from: date, calendar: .current)
    }
}
