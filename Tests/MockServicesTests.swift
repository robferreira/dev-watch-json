import XCTest
@testable import DevWatchCore

@MainActor
final class MockServicesTests: XCTestCase {
    func testHealthMockReturnsConfiguredIntegerAndCountsRequests() async {
        let health = MockHealthService()
        health.stepsResult = .success(0)
        let steps = try? await health.stepsToday(now: Date())
        XCTAssertEqual(steps, 0)
        XCTAssertEqual(health.stepsRequests, 1)

        health.stepsResult = .failure(.permissionDenied)
        do {
            _ = try await health.stepsToday(now: Date())
            XCTFail("a falha configurada deveria ser lançada")
        } catch let error as HealthServiceError {
            XCTAssertEqual(error, .permissionDenied)
        } catch {
            XCTFail("erro inesperado")
        }
    }

    func testWeatherMockReturnsNetworkFailureWithoutInventingATemperature() async {
        let weather = MockWeatherService(
            response: .failure(.network, locationPermission: .authorized)
        )
        let response = await weather.currentTemperature(now: Date())
        XCTAssertEqual(response, .failure(.network, locationPermission: .authorized))
        XCTAssertEqual(response.result, .failure(.network))
        XCTAssertEqual(MockWeatherService.sampleTemperature, "23°C")
    }

    func testBatteryMockReportsMonitoringAndTheConfiguredReading() {
        let battery = MockBatteryService()
        XCTAssertFalse(battery.isMonitoring)
        battery.startMonitoring()
        XCTAssertTrue(battery.isMonitoring)
        XCTAssertEqual(battery.currentReading().percentage, .available("78%"))
        XCTAssertEqual(battery.currentReading().powerState, .unplugged)

        battery.reading = BatteryReading(
            percentage: .unavailable(.unknown),
            powerState: .unknown
        )
        XCTAssertEqual(battery.currentReading().percentage, .unavailable(.unknown))
        battery.stopMonitoring()
        XCTAssertFalse(battery.isMonitoring)
    }
}
