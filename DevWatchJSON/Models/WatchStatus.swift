import Foundation

/// Estado de uma permissão relevante para o dashboard.
///
/// HealthKit não informa se a leitura foi concedida. Nesse caso o app usa
/// `.requested` depois que a solicitação termina sem erro. Localização pode
/// usar `.authorized`, porque o sistema revela o status.
public enum PermissionState: Equatable, Sendable {
    case unknown
    case notDetermined
    case requested
    case authorized
    case denied
    case unavailable
}

public enum UnavailableReason: Equatable, Sendable {
    case permissionDenied
    case noData
    case network
    case unknown
    case failed
    case unavailable
}

public enum DataAvailability<Value: Equatable & Sendable>: Equatable, Sendable {
    case loading
    case available(Value)
    case unavailable(UnavailableReason)

    var isAvailable: Bool {
        if case .available = self {
            return true
        }
        return false
    }
}

public enum BatteryPowerState: Equatable, Sendable {
    case unknown
    case unplugged
    case charging
    case full
}

public struct BatteryReading: Equatable, Sendable {
    public var percentage: DataAvailability<String>
    public var powerState: BatteryPowerState

    public init(percentage: DataAvailability<String>, powerState: BatteryPowerState) {
        self.percentage = percentage
        self.powerState = powerState
    }
}

public struct WatchStatus: Equatable, Sendable {
    public var date: String
    public var time: String
    public var steps: DataAvailability<Int>
    public var weather: DataAvailability<String>
    public var battery: DataAvailability<String>
    public var batteryPowerState: BatteryPowerState
    public var isLoading: Bool
    public var healthPermission: PermissionState
    public var locationPermission: PermissionState
    public var weatherAttribution: String?

    static func initial(date: String, time: String) -> WatchStatus {
        WatchStatus(
            date: date,
            time: time,
            steps: .loading,
            weather: .loading,
            battery: .loading,
            batteryPowerState: .unknown,
            isLoading: true,
            healthPermission: .unknown,
            locationPermission: .unknown,
            weatherAttribution: nil
        )
    }
}
