import Foundation

enum HealthServiceError: Error, Equatable, Sendable {
    case permissionDenied
    case notDetermined
    case unavailable
    case failed

    var reason: UnavailableReason {
        switch self {
        case .permissionDenied, .notDetermined:
            return .permissionDenied
        case .unavailable:
            return .unavailable
        case .failed:
            return .failed
        }
    }
}

enum WeatherFailure: Error, Equatable, Sendable {
    case permissionDenied
    case network
    case unavailable
    case failed
    /// A consulta foi substituída ou cancelada. Não altera o status visível.
    case cancelled

    var reason: UnavailableReason {
        switch self {
        case .permissionDenied:
            return .permissionDenied
        case .network:
            return .network
        case .unavailable, .cancelled:
            return .unavailable
        case .failed:
            return .failed
        }
    }
}

struct WeatherResponse: Equatable, Sendable {
    var result: Result<String, WeatherFailure>
    var locationPermission: PermissionState
    var attribution: String?

    static func success(
        _ temperature: String,
        locationPermission: PermissionState = .authorized,
        attribution: String? = nil
    ) -> WeatherResponse {
        WeatherResponse(
            result: .success(temperature),
            locationPermission: locationPermission,
            attribution: attribution
        )
    }

    static func failure(
        _ failure: WeatherFailure,
        locationPermission: PermissionState
    ) -> WeatherResponse {
        WeatherResponse(
            result: .failure(failure),
            locationPermission: locationPermission,
            attribution: nil
        )
    }
}

protocol DateTimeProviding: Sendable {
    func now() -> Date
    func formattedDate(from date: Date) -> String
    func formattedTime(from date: Date) -> String
}

@MainActor
protocol HealthServiceProtocol: AnyObject {
    func requestAuthorization() async -> PermissionState
    func stepsToday(now: Date) async throws -> Int
    func startObserving(onChange: @escaping @MainActor () -> Void)
    func stopObserving()
}

@MainActor
protocol WeatherServiceProtocol: AnyObject {
    func currentTemperature(now: Date) async -> WeatherResponse
    func cancel()
}

@MainActor
protocol BatteryServiceProtocol: AnyObject {
    func startMonitoring()
    func stopMonitoring()
    func currentReading() -> BatteryReading
}
