import Foundation

@MainActor
public final class MockBatteryService: BatteryServiceProtocol {
    var reading = BatteryReading(
        percentage: .available("78%"),
        powerState: .unplugged
    )
    private(set) var isMonitoring = false

    public init() {}

    public func startMonitoring() {
        isMonitoring = true
    }

    public func stopMonitoring() {
        isMonitoring = false
    }

    public func currentReading() -> BatteryReading {
        reading
    }
}
