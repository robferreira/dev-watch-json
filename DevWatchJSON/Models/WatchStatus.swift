import Foundation

/// Estado de uma permissão relevante para o dashboard.
///
/// HealthKit não informa se a leitura foi concedida. Nesse caso o app usa
/// `.requested` depois que a solicitação termina sem erro. Localização pode
/// usar `.authorized`, porque o sistema revela o status.
enum PermissionState: Equatable, Sendable {
    case unknown
    case notDetermined
    case requested
    case authorized
    case denied
    case unavailable
}

enum UnavailableReason: Equatable, Sendable {
    case permissionDenied
    case noData
    case network
    case unknown
    case failed
    case unavailable
}

enum DataAvailability<Value: Equatable & Sendable>: Equatable, Sendable {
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

enum BatteryPowerState: Equatable, Sendable {
    case unknown
    case unplugged
    case charging
    case full
}

struct BatteryReading: Equatable, Sendable {
    var percentage: DataAvailability<String>
    var powerState: BatteryPowerState
}

struct WatchStatus: Equatable, Sendable {
    var date: String
    var time: String
    var steps: DataAvailability<Int>
    var weather: DataAvailability<String>
    var battery: DataAvailability<String>
    var batteryPowerState: BatteryPowerState
    var isLoading: Bool
    var healthPermission: PermissionState
    var locationPermission: PermissionState
    var weatherAttribution: String?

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
