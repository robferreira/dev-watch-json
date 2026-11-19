import XCTest
@testable import DevWatchCore

final class ComplicationSnapshotTests: XCTestCase {
    func testAvailableValuesFollowTheComplicationExample() {
        let snapshot = ComplicationSnapshot.make(
            from: status(steps: .available(8421), weather: .available("24°C"), battery: .available("78%")),
            now: Date(timeIntervalSince1970: 10),
            locale: Locale(identifier: "pt_BR")
        )

        XCTAssertEqual(snapshot.steps, .string("8.421"))
        XCTAssertEqual(snapshot.weather, .string("24°C"))
        XCTAssertEqual(snapshot.battery, .string("78%"))
    }

    func testEnglishGroupingUsesAComma() {
        let text = ComplicationSnapshot.groupedSteps(8421, locale: Locale(identifier: "en_US"))
        XCTAssertEqual(text, "8,421")
    }

    func testMissingValuesMatchTheAppFallbacks() {
        let snapshot = ComplicationSnapshot.make(
            from: status(
                steps: .unavailable(.permissionDenied),
                weather: .unavailable(.network),
                battery: .unavailable(.unknown)
            ),
            now: Date(timeIntervalSince1970: 10),
            locale: Locale(identifier: "pt_BR")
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
            now: Date(timeIntervalSince1970: 10),
            locale: Locale(identifier: "pt_BR")
        )
        XCTAssertEqual(snapshot.steps, .string("0"))
    }

    func testPendingDoesNotEraseAPreviousReading() {
        let previous = ComplicationSnapshot.sample
        let proposed = ComplicationSnapshot(
            steps: .pending,
            weather: .string("--"),
            battery: .pending,
            updatedAt: Date(timeIntervalSince1970: 20)
        )

        let resolved = proposed.resolvingPending(with: previous)
        XCTAssertEqual(resolved.steps, .string("8.421"))
        XCTAssertEqual(resolved.weather, .string("--"))
        XCTAssertEqual(resolved.battery, .string("78%"))
    }

    func testEntirelyPendingSnapshotIsNotUsableYet() {
        let snapshot = ComplicationSnapshot.make(
            from: .initial(date: "seg, 16 nov", time: "14:01"),
            now: Date(timeIntervalSince1970: 0),
            locale: Locale(identifier: "pt_BR")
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
