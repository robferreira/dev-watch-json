import Foundation

@MainActor
final class MockBatteryService: BatteryServiceProtocol {
    var reading = BatteryReading(
        percentage: .available("78%"),
        powerState: .unplugged
    )
    private(set) var isMonitoring = false

    func startMonitoring() {
        isMonitoring = true
    }

    func stopMonitoring() {
        isMonitoring = false
    }

    func currentReading() -> BatteryReading {
        reading
    }
}
