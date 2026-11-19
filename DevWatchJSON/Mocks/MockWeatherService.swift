import Foundation

@MainActor
public final class MockWeatherService: WeatherServiceProtocol {
    /// Valor de exemplo do layout. Não é uma medição.
    public static let sampleTemperature = "23°C"

    var response: WeatherResponse
    private(set) var cancelCount = 0
    private(set) var requestCount = 0

    public init(response: WeatherResponse = .failure(.unavailable, locationPermission: .unavailable)) {
        self.response = response
    }

    public func currentTemperature(now: Date) async -> WeatherResponse {
        requestCount += 1
        return response
    }

    public func cancel() {
        cancelCount += 1
    }
}
