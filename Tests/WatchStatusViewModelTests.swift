import XCTest
@testable import DevWatchCore

@MainActor
final class WatchStatusViewModelTests: XCTestCase {
    func testInitialClockAndLoadingState() {
        let clock = sampleClock()
        let (viewModel, _, _, _) = makeViewModel(clock: clock)

        XCTAssertEqual(viewModel.status.date, "mon, 16 nov")
        XCTAssertEqual(viewModel.status.time, "14:01")
        XCTAssertTrue(viewModel.status.isLoading)
        XCTAssertEqual(viewModel.status.steps, .loading)
        XCTAssertEqual(viewModel.status.weather, .loading)
        XCTAssertEqual(viewModel.status.battery, .loading)
    }

    func testAppearLoadsStepsAsIntegerWeatherAndBattery() async {
        let (viewModel, health, _, battery) = makeViewModel(clock: sampleClock())
        await viewModel.onAppear()

        XCTAssertFalse(viewModel.status.isLoading)
        XCTAssertEqual(viewModel.status.steps, .available(8241))
        XCTAssertEqual(health.stepsRequests, 1)
        XCTAssertEqual(viewModel.status.weather, .available("23°C"))
        XCTAssertEqual(viewModel.status.battery, .available("78%"))
        XCTAssertEqual(viewModel.status.batteryPowerState, .unplugged)
        XCTAssertTrue(battery.isMonitoring)
        XCTAssertEqual(viewModel.status.healthPermission, .requested)
        XCTAssertEqual(viewModel.status.locationPermission, .authorized)

        guard case let .available(steps) = viewModel.status.steps else {
            return XCTFail("passos indisponíveis")
        }
        XCTAssertEqual(steps, 8241)
        XCTAssertTrue(type(of: steps) == Int.self)
    }

    func testMinuteTickAdvancesTheClockWithoutSeconds() {
        let clock = sampleClock()
        let (viewModel, _, _, _) = makeViewModel(clock: clock)
        clock.date = makeDate(clock.calendar, 2026, 11, 16, 14, 2, 59)
        viewModel.handleMinuteTick(clock.date)
        XCTAssertEqual(viewModel.status.time, "14:02")

        clock.date = makeDate(clock.calendar, 2026, 11, 17, 0, 0, 10)
        viewModel.handleMinuteTick(clock.date)
        XCTAssertEqual(viewModel.status.date, "tue, 17 nov")
        XCTAssertEqual(viewModel.status.time, "00:00")
    }

    func testDeniedHealthPermissionDoesNotQuerySteps() async {
        let health = MockHealthService()
        health.permission = .denied
        let (viewModel, _, _, _) = makeViewModel(clock: sampleClock(), health: health)
        await viewModel.onAppear()

        XCTAssertEqual(viewModel.status.healthPermission, .denied)
        XCTAssertEqual(viewModel.status.steps, .unavailable(.permissionDenied))
        XCTAssertEqual(health.stepsRequests, 0)
        XCTAssertEqual(StatusJSON.stepsToken(viewModel.status.steps), .null)
    }

    func testHealthFailureOnFirstLoadAndPreservedValueAfterwards() async {
        let health = MockHealthService()
        health.stepsResult = .failure(.failed)
        let (viewModel, _, _, _) = makeViewModel(clock: sampleClock(), health: health)
        await viewModel.onAppear()
        XCTAssertEqual(viewModel.status.steps, .unavailable(.failed))

        health.stepsResult = .success(100)
        await viewModel.refreshHealth()
        XCTAssertEqual(viewModel.status.steps, .available(100))

        health.stepsResult = .failure(.failed)
        await viewModel.refreshHealth()
        XCTAssertEqual(viewModel.status.steps, .available(100))
    }

    func testZeroStepsStayAvailable() async {
        let health = MockHealthService()
        health.stepsResult = .success(0)
        let (viewModel, _, _, _) = makeViewModel(clock: sampleClock(), health: health)
        await viewModel.onAppear()
        XCTAssertEqual(viewModel.status.steps, .available(0))
        XCTAssertEqual(StatusJSON.stepsToken(viewModel.status.steps).sourceText, "0")
    }

    func testWeatherNetworkFailureAndPreservation() async {
        let weather = MockWeatherService(
            response: .failure(.network, locationPermission: .authorized)
        )
        let (viewModel, _, _, _) = makeViewModel(clock: sampleClock(), weather: weather)
        await viewModel.onAppear()

        XCTAssertEqual(viewModel.status.weather, .unavailable(.network))
        XCTAssertEqual(viewModel.status.locationPermission, .authorized)
        XCTAssertEqual(StatusJSON.weatherToken(viewModel.status.weather).sourceText, "\"--\"")

        weather.response = .success("19°C")
        await viewModel.refreshWeather()
        XCTAssertEqual(viewModel.status.weather, .available("19°C"))

        weather.response = .failure(.network, locationPermission: .authorized)
        await viewModel.refreshWeather()
        XCTAssertEqual(viewModel.status.weather, .available("19°C"))
    }

    func testCancelledWeatherDoesNotClearThePreviousValue() async {
        let weather = MockWeatherService(response: .success("23°C"))
        let (viewModel, _, _, _) = makeViewModel(clock: sampleClock(), weather: weather)
        await viewModel.onAppear()

        weather.response = .failure(.cancelled, locationPermission: .denied)
        await viewModel.refreshWeather()

        XCTAssertEqual(viewModel.status.weather, .available("23°C"))
        XCTAssertEqual(viewModel.status.locationPermission, .authorized)
    }

    func testBlankWeatherIsUnavailable() async {
        let weather = MockWeatherService(response: .success("   "))
        let (viewModel, _, _, _) = makeViewModel(clock: sampleClock(), weather: weather)
        await viewModel.onAppear()
        XCTAssertEqual(viewModel.status.weather, .unavailable(.failed))
    }

    func testUnknownBatteryAndPreservation() async {
        let battery = MockBatteryService()
        battery.reading = BatteryReading(
            percentage: .unavailable(.unknown),
            powerState: .unknown
        )
        let (viewModel, _, _, _) = makeViewModel(clock: sampleClock(), battery: battery)
        await viewModel.onAppear()

        XCTAssertEqual(viewModel.status.battery, .unavailable(.unknown))
        XCTAssertEqual(StatusJSON.batteryToken(viewModel.status.battery), .null)

        battery.reading = BatteryReading(percentage: .available("80%"), powerState: .charging)
        viewModel.refreshBattery()
        XCTAssertEqual(viewModel.status.battery, .available("80%"))
        XCTAssertEqual(viewModel.status.batteryPowerState, .charging)
        XCTAssertTrue(StatusJSON.batteryToken(viewModel.status.battery).sourceText.contains("%"))

        battery.reading = BatteryReading(
            percentage: .unavailable(.unknown),
            powerState: .unplugged
        )
        viewModel.refreshBattery()
        XCTAssertEqual(viewModel.status.battery, .available("80%"))
        XCTAssertEqual(viewModel.status.batteryPowerState, .unplugged)
    }

    func testObserverUpdatesSteps() async {
        let (viewModel, health, _, _) = makeViewModel(clock: sampleClock())
        await viewModel.onAppear()
        health.stepsResult = .success(9000)
        health.emitChange()
        await viewModel.waitForPendingHealthRefresh()
        XCTAssertEqual(viewModel.status.steps, .available(9000))
    }

    func testDisappearStopsServices() async {
        let (viewModel, health, weather, battery) = makeViewModel(clock: sampleClock())
        await viewModel.onAppear()
        viewModel.onDisappear()

        XCTAssertFalse(battery.isMonitoring)
        XCTAssertEqual(health.stopCount, 1)
        XCTAssertGreaterThanOrEqual(weather.cancelCount, 1)
    }

    func testScenePhaseBeforeAppearDoesNothing() {
        let (viewModel, health, _, battery) = makeViewModel(clock: sampleClock())
        viewModel.handleScenePhase(isActive: false)
        XCTAssertEqual(health.stopCount, 0)
        XCTAssertFalse(battery.isMonitoring)
    }
}
