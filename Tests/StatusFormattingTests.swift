import XCTest
@testable import DevWatchCore

final class StatusFormattingTests: XCTestCase {
    func testDateFormatAndTimeZone() {
        let utc = gregorian(secondsFromGMT: 0)
        let brazil = gregorian(secondsFromGMT: -3 * 60 * 60)
        let date = makeDate(utc, 2026, 11, 16, 2, 30, 45)

        XCTAssertEqual(StatusFormatting.dateString(from: date, calendar: utc), "seg, 16 nov")
        XCTAssertEqual(StatusFormatting.timeString(from: date, calendar: utc), "02:30")
        XCTAssertEqual(StatusFormatting.dateString(from: date, calendar: brazil), "dom, 15 nov")
        XCTAssertEqual(StatusFormatting.timeString(from: date, calendar: brazil), "23:30")
    }

    func testDateLanguageFollowsTheCalendarLocale() {
        let portuguese = gregorian(secondsFromGMT: 0, locale: "pt_BR")
        let english = gregorian(secondsFromGMT: 0, locale: "en_US")
        let date = makeDate(portuguese, 2026, 11, 16, 12, 0, 0)

        XCTAssertEqual(StatusFormatting.dateString(from: date, calendar: portuguese), "seg, 16 nov")
        XCTAssertEqual(StatusFormatting.dateString(from: date, calendar: english), "mon, 16 nov")
    }

    func testTwentyFourHourClockWithoutSeconds() {
        let calendar = gregorian(secondsFromGMT: 0)
        let samples = [
            (0, 5, 59, "00:05"),
            (14, 1, 30, "14:01"),
            (23, 59, 59, "23:59"),
        ]

        for (hour, minute, second, expected) in samples {
            let date = makeDate(calendar, 2026, 11, 16, hour, minute, second)
            let time = StatusFormatting.timeString(from: date, calendar: calendar)
            XCTAssertEqual(time, expected)
            XCTAssertEqual(time.count, 5)
            XCTAssertFalse(time.contains("AM"))
            XCTAssertFalse(time.contains("PM"))
            XCTAssertFalse(time.contains("am"))
        }
    }

    func testBatteryPercentage() {
        XCTAssertEqual(StatusFormatting.batteryPercentage(fromLevel: 0), "0%")
        XCTAssertEqual(StatusFormatting.batteryPercentage(fromLevel: 1), "100%")
        XCTAssertEqual(StatusFormatting.batteryPercentage(fromLevel: 0.5), "50%")
        XCTAssertEqual(StatusFormatting.batteryPercentage(fromLevel: 0.25), "25%")
        XCTAssertEqual(StatusFormatting.batteryPercentage(fromLevel: 0.125), "13%")
        XCTAssertNil(StatusFormatting.batteryPercentage(fromLevel: -1))
        XCTAssertNil(StatusFormatting.batteryPercentage(fromLevel: 1.01))
        XCTAssertNil(StatusFormatting.batteryPercentage(fromLevel: .nan))
        XCTAssertNil(StatusFormatting.batteryPercentage(fromLevel: -.infinity))

        let known = StatusFormatting.batteryPercentage(fromLevel: 0.5)
        XCTAssertTrue(known?.hasSuffix("%") == true)
        XCTAssertFalse(known?.contains("\"") == true)
    }

    func testTemperatureCelsius() {
        XCTAssertEqual(StatusFormatting.temperatureCelsius(23.4), "23°C")
        XCTAssertEqual(StatusFormatting.temperatureCelsius(23.5), "24°C")
        XCTAssertEqual(StatusFormatting.temperatureCelsius(-3.2), "-3°C")
        XCTAssertEqual(StatusFormatting.temperatureCelsius(-3.5), "-4°C")
        XCTAssertEqual(StatusFormatting.temperatureCelsius(-0.4), "0°C")
        XCTAssertNil(StatusFormatting.temperatureCelsius(.nan))
        XCTAssertNil(StatusFormatting.temperatureCelsius(.infinity))
    }
}
