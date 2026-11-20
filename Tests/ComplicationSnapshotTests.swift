import XCTest
@testable import DevWatchCore

final class ComplicationSnapshotTests: XCTestCase {
    func testAvailableValuesFollowTheComplicationExample() {
        let snapshot = ComplicationSnapshot.make(
            from: status(steps: .available(8421), weather: .available("24°C"), battery: .available("78%")),
            now: Date(timeIntervalSince1970: 10)
        )

        XCTAssertEqual(snapshot.steps, .number(8421))
        XCTAssertEqual(snapshot.weather, .string("24°C"))
        XCTAssertEqual(snapshot.battery, .string("78%"))
        XCTAssertEqual(snapshot.steps.plainText, "8421")
    }

    func testLocalDateIsDayMonthYearWithoutTime() {
        let calendar = gregorian(secondsFromGMT: -3 * 3600, locale: "pt_BR")
        let evening = makeDate(calendar, 2026, 11, 19, 23, 45)
        XCTAssertEqual(
            ComplicationSnapshot.localDateText(from: evening, calendar: calendar),
            "19/11/2026"
        )

        let snapshot = ComplicationSnapshot.make(
            from: status(steps: .available(8421), weather: .available("24°C"), battery: .available("78%")),
            now: evening,
            calendar: calendar
        )
        XCTAssertEqual(snapshot.date, .string("19/11/2026"))
        XCTAssertFalse(snapshot.date.plainText.contains(":"))

        let next = ComplicationSnapshot.nextLocalDay(after: evening, calendar: calendar)
        let parts = calendar.dateComponents([.year, .month, .day, .hour, .minute], from: next)
        XCTAssertEqual(parts.year, 2026)
        XCTAssertEqual(parts.month, 11)
        XCTAssertEqual(parts.day, 20)
        XCTAssertEqual(parts.hour, 0)
        XCTAssertEqual(parts.minute, 0)
        XCTAssertEqual(snapshot.withLocalDate(next, calendar: calendar).date, .string("20/11/2026"))
    }

    func testMissingValuesMatchTheAppFallbacks() {
        let snapshot = ComplicationSnapshot.make(
            from: status(
                steps: .unavailable(.permissionDenied),
                weather: .unavailable(.network),
                battery: .unavailable(.unknown)
            ),
            now: Date(timeIntervalSince1970: 10)
        )

        XCTAssertEqual(snapshot.displayedSteps, .null)
        XCTAssertEqual(snapshot.displayedWeather, .string("--"))
        XCTAssertEqual(snapshot.displayedBattery, .null)
        XCTAssertEqual(StatusJSON.stepsToken(.unavailable(.permissionDenied)), .null)
        XCTAssertEqual(StatusJSON.weatherToken(.unavailable(.network)).sourceText, "\"--\"")
        XCTAssertEqual(StatusJSON.batteryToken(.unavailable(.unknown)), .null)
    }

    func testZeroStepsStayVisible() {
        let snapshot = ComplicationSnapshot.make(
            from: status(steps: .available(0), weather: .available("23°C"), battery: .available("100%")),
            now: Date(timeIntervalSince1970: 10)
        )
        XCTAssertEqual(snapshot.steps, .number(0))
    }

    func testPendingDoesNotEraseAPreviousReading() {
        let previous = ComplicationSnapshot.sample
        let proposed = ComplicationSnapshot(
            date: .string("19/11/2026"),
            steps: .pending,
            weather: .string("--"),
            battery: .pending,
            updatedAt: Date(timeIntervalSince1970: 20)
        )

        let resolved = proposed.resolvingPending(with: previous)
        XCTAssertEqual(resolved.steps, .number(8421))
        XCTAssertEqual(resolved.date, .string("19/11/2026"))
        XCTAssertEqual(resolved.weather, .string("--"))
        XCTAssertEqual(resolved.battery, .string("78%"))
    }

    func testEntirelyPendingSnapshotIsNotUsableYet() {
        let snapshot = ComplicationSnapshot.make(
            from: .initial(date: "seg, 16 nov", time: "14:01"),
            now: Date(timeIntervalSince1970: 0)
        )
        XCTAssertFalse(snapshot.hasResolvedValue)
    }

    func testStoreRoundTrip() {
        let suite = "test.devwatch.complication.\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: suite)
        defer { defaults?.removePersistentDomain(forName: suite) }

        ComplicationSnapshotStore.save(.sample, defaults: defaults)
        XCTAssertEqual(ComplicationSnapshotStore.load(defaults: defaults), .sample)
    }

    private func status(
        steps: DataAvailability<Int>,
        weather: DataAvailability<String>,
        battery: DataAvailability<String>
    ) -> WatchStatus {
        var status = WatchStatus.initial(date: "seg, 16 nov", time: "14:01")
        status.steps = steps
        status.weather = weather
        status.battery = battery
        return status
    }
}
