import CoreLocation
import DevWatchCore
import Foundation
import WeatherKit

/// Clima real via WeatherKit. Só entra no app quando
/// `AppConfiguration.usesWeatherKit` é `true`.
///
/// Exige, na conta Apple e no Xcode:
/// - Apple Developer Program
/// - capability WeatherKit no App ID
/// - entitlement `com.apple.developer.weatherkit` no perfil de assinatura
/// - `NSLocationWhenInUseUsageDescription`
///
/// A localização pedida é "quando em uso", com precisão de 1 km.
/// Não há atualização contínua nem modo de localização em segundo plano.
/// A temperatura fica em cache por 30 minutos.
///
/// A chamada usada é `weather(for:including: .current)`.
/// A atribuição legal usa `WeatherAttribution.legalAttributionText`.
/// Os dois pontos precisam ser confirmados na compilação do Xcode.
@MainActor
final class WeatherKitService: WeatherServiceProtocol {
    private let manager: CLLocationManager
    private let proxy = LocationProxy()
    private let cache: WeatherCache
    private var locationContinuation: CheckedContinuation<CLLocation, Error>?
    private var authorizationContinuation: CheckedContinuation<CLAuthorizationStatus, Never>?
    private var locationTimeout: Task<Void, Never>?
    private var authorizationTimeout: Task<Void, Never>?
    private var requestID = 0
    private var lastAttribution: String?

    /// Argumento padrão é contexto síncrono não isolado. O `init` de `WeatherCache`
    /// é do ator principal, então o cache é criado aqui dentro.
    init(cache: WeatherCache? = nil, manager: CLLocationManager? = nil) {
        let manager = manager ?? CLLocationManager()
        self.cache = cache ?? WeatherCache()
        self.manager = manager
        manager.delegate = proxy
        manager.desiredAccuracy = kCLLocationAccuracyKilometer
        bindProxy()
    }

    public func currentTemperature(now: Date) async -> WeatherResponse {
        requestID += 1
        let requestID = self.requestID
        cancelInFlightContinuations()

        let knownStatus = manager.authorizationStatus
        if knownStatus == .denied || knownStatus == .restricted {
            return .failure(.permissionDenied, locationPermission: .denied)
        }

        if let cached = cache.load(now: now) {
            return .success(
                cached.temperatureText,
                locationPermission: mapAuthorization(knownStatus),
                attribution: cached.attribution ?? lastAttribution
            )
        }

        let status = await resolveAuthorization()
        guard requestID == self.requestID else {
            return .failure(.cancelled, locationPermission: .unknown)
        }

        let permission = mapAuthorization(status)
        guard status == .authorizedWhenInUse || status == .authorizedAlways else {
            let failure: WeatherFailure = (status == .denied || status == .restricted)
                ? .permissionDenied
                : .unavailable
            return .failure(failure, locationPermission: permission)
        }

        do {
            let location = try await requestOneLocation()
            guard requestID == self.requestID else {
                return .failure(.cancelled, locationPermission: permission)
            }
            let current = try await WeatherService.shared.weather(for: location, including: .current)
            guard requestID == self.requestID else {
                return .failure(.cancelled, locationPermission: permission)
            }
            guard let text = StatusFormatting.temperatureCelsius(current.temperature.converted(to: .celsius).value) else {
                return .failure(.failed, locationPermission: permission)
            }
            let attribution = await loadAttribution()
            guard requestID == self.requestID else {
                return .failure(.cancelled, locationPermission: permission)
            }
            cache.save(text, at: now, attribution: attribution)
            return .success(text, locationPermission: .authorized, attribution: attribution)
        } catch is CancellationError {
            return .failure(.cancelled, locationPermission: permission)
        } catch let failure as WeatherFailure {
            return .failure(failure, locationPermission: permission)
        } catch {
            return .failure(Self.map(error), locationPermission: permission)
        }
    }

    public func cancel() {
        requestID += 1
        cancelInFlightContinuations()
        manager.stopUpdatingLocation()
    }

    private func bindProxy() {
        proxy.onAuthorization = { [weak self] status in
            Task { @MainActor in
                self?.handleAuthorization(status)
            }
        }
        proxy.onLocation = { [weak self] location in
            Task { @MainActor in
                guard let self else {
                    return
                }
                if let location {
                    self.finishLocation(returning: location)
                } else {
                    self.finishLocation(throwing: WeatherFailure.unavailable)
                }
            }
        }
        proxy.onFailure = { [weak self] error in
            Task { @MainActor in
                self?.finishLocation(throwing: error)
            }
        }
    }

    private func resolveAuthorization() async -> CLAuthorizationStatus {
        let status = manager.authorizationStatus
        if status != .notDetermined {
            return status
        }
        return await withCheckedContinuation { continuation in
            authorizationContinuation = continuation
            manager.requestWhenInUseAuthorization()
            authorizationTimeout = Task { [weak self] in
                try? await Task.sleep(nanoseconds: 20_000_000_000)
                guard let self else {
                    return
                }
                self.finishAuthorization(self.manager.authorizationStatus)
            }
        }
    }

    private func requestOneLocation() async throws -> CLLocation {
        try await withCheckedThrowingContinuation { continuation in
            locationContinuation = continuation
            locationTimeout = Task { [weak self] in
                try? await Task.sleep(nanoseconds: 15_000_000_000)
                self?.finishLocation(throwing: WeatherFailure.unavailable)
            }
            manager.requestLocation()
        }
    }

    private func handleAuthorization(_ status: CLAuthorizationStatus) {
        guard status != .notDetermined else {
            return
        }
        finishAuthorization(status)
    }

    private func finishAuthorization(_ status: CLAuthorizationStatus) {
        authorizationTimeout?.cancel()
        authorizationTimeout = nil
        guard let continuation = authorizationContinuation else {
            return
        }
        authorizationContinuation = nil
        continuation.resume(returning: status)
    }

    private func finishLocation(returning location: CLLocation) {
        locationTimeout?.cancel()
        locationTimeout = nil
        guard let continuation = locationContinuation else {
            return
        }
        locationContinuation = nil
        continuation.resume(returning: location)
    }

    private func finishLocation(throwing error: Error) {
        locationTimeout?.cancel()
        locationTimeout = nil
        guard let continuation = locationContinuation else {
            return
        }
        locationContinuation = nil
        continuation.resume(throwing: error)
    }

    private func cancelInFlightContinuations() {
        authorizationTimeout?.cancel()
        locationTimeout?.cancel()
        finishLocation(throwing: CancellationError())
        if authorizationContinuation != nil {
            finishAuthorization(manager.authorizationStatus)
        }
    }

    private func loadAttribution() async -> String? {
        if let lastAttribution {
            return lastAttribution
        }
        do {
            let attribution = try await WeatherService.shared.attribution
            let text = attribution.legalAttributionText.trimmingCharacters(in: .whitespacesAndNewlines)
            lastAttribution = text.isEmpty ? nil : text
            return lastAttribution
        } catch {
            return nil
        }
    }

    private func mapAuthorization(_ status: CLAuthorizationStatus) -> PermissionState {
        switch status {
        case .notDetermined:
            return .notDetermined
        case .restricted, .denied:
            return .denied
        case .authorizedWhenInUse, .authorizedAlways:
            return .authorized
        @unknown default:
            return .unknown
        }
    }

    nonisolated private static func map(_ error: Error) -> WeatherFailure {
        if error is CancellationError {
            return .cancelled
        }
        if let locationError = error as? CLError {
            switch locationError.code {
            case .denied:
                return .permissionDenied
            case .network:
                return .network
            default:
                return .unavailable
            }
        }
        let bridged = error as NSError
        if bridged.domain == NSURLErrorDomain {
            return .network
        }
        return .failed
    }
}

/// Delegate isolado do `CLLocationManager`. O serviço principal não é `NSObject`,
/// o que evita conflito de isolamento do `init` no Swift 6.
private final class LocationProxy: NSObject, CLLocationManagerDelegate {
    var onAuthorization: (@Sendable (CLAuthorizationStatus) -> Void)?
    var onLocation: (@Sendable (CLLocation?) -> Void)?
    var onFailure: (@Sendable (Error) -> Void)?

    func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {
        onAuthorization?(manager.authorizationStatus)
    }

    func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        onLocation?(locations.last)
    }

    func locationManager(_ manager: CLLocationManager, didFailWithError error: Error) {
        onFailure?(error)
    }
}
