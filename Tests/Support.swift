import Foundation
@testable import DevWatchCore

func gregorian(secondsFromGMT: Int, locale: String = "pt_BR") -> Calendar {
    var calendar = Calendar(identifier: .gregorian)
    calendar.timeZone = TimeZone(secondsFromGMT: secondsFromGMT)!
    calendar.locale = Locale(identifier: locale)
    return calendar
}

func makeDate(
    _ calendar: Calendar,
    _ year: Int,
    _ month: Int,
    _ day: Int,
    _ hour: Int,
    _ minute: Int,
    _ second: Int = 0
) -> Date {
    var components = DateComponents()
    components.calendar = calendar
    components.timeZone = calendar.timeZone
    components.year = year
    components.month = month
    components.day = day
    components.hour = hour
    components.minute = minute
    components.second = second
    return calendar.date(from: components)!
}

final class FixedClock: DateTimeProviding, @unchecked Sendable {
    var date: Date
    var calendar: Calendar

    init(date: Date, calendar: Calendar) {
        self.date = date
        self.calendar = calendar
    }

    func now() -> Date {
        date
    }

    func formattedDate(from date: Date) -> String {
        StatusFormatting.dateString(from: date, calendar: calendar)
    }

    func formattedTime(from date: Date) -> String {
        StatusFormatting.timeString(from: date, calendar: calendar)
    }
}

@MainActor
func makeViewModel(
    clock: FixedClock,
    health: MockHealthService = MockHealthService(),
    weather: MockWeatherService = MockWeatherService(
        response: .success(MockWeatherService.sampleTemperature)
    ),
    battery: MockBatteryService = MockBatteryService(),
    healthDebounceNanoseconds: UInt64 = 0
) -> (
    WatchStatusViewModel,
    MockHealthService,
    MockWeatherService,
    MockBatteryService
) {
    let viewModel = WatchStatusViewModel(
        dateTime: clock,
        health: health,
        weather: weather,
        battery: battery,
        healthDebounceNanoseconds: healthDebounceNanoseconds
    )
    return (viewModel, health, weather, battery)
}

@MainActor
func sampleClock() -> FixedClock {
    let calendar = gregorian(secondsFromGMT: -3 * 60 * 60)
    let date = makeDate(calendar, 2026, 11, 16, 14, 1, 30)
    return FixedClock(date: date, calendar: calendar)
}
