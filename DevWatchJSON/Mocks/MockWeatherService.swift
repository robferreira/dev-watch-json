import Foundation

@MainActor
final class MockWeatherService: WeatherServiceProtocol {
    /// Valor de exemplo do layout. Não é uma medição.
    static let sampleTemperature = "23°C"

    var response: WeatherResponse
    private(set) var cancelCount = 0
    private(set) var requestCount = 0

    init(response: WeatherResponse = .failure(.unavailable, locationPermission: .unavailable)) {
        self.response = response
    }

    func currentTemperature(now: Date) async -> WeatherResponse {
        requestCount += 1
        return response
    }

    func cancel() {
        cancelCount += 1
    }
}
