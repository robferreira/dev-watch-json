import DevWatchCore
import Foundation

enum AppConfiguration {
    /// WeatherKit exige Apple Developer Program, a capability no App ID e o
    /// entitlement `com.apple.developer.weatherkit`. Com `false`, o app não
    /// inventa temperatura: `weather` aparece como `"--"`.
    ///
    /// Para ligar o serviço real:
    /// 1. Habilite WeatherKit em Signing & Capabilities.
    /// 2. Adicione o entitlement ao perfil.
    /// 3. Mude este valor para `true`.
    static let usesWeatherKit = false
}

@MainActor
enum AppDependencies {
    static func makeViewModel() -> WatchStatusViewModel {
        let weather: any WeatherServiceProtocol
        if AppConfiguration.usesWeatherKit {
            weather = WeatherKitService()
        } else {
            weather = MockWeatherService(
                response: .failure(.unavailable, locationPermission: .unavailable)
            )
        }

        return WatchStatusViewModel(
            dateTime: DateTimeService(),
            health: HealthService(),
            weather: weather,
            battery: BatteryService()
        )
    }

    static func preview() -> WatchStatusViewModel {
        WatchStatusViewModel(
            dateTime: DateTimeService(),
            health: MockHealthService(),
            weather: MockWeatherService(response: .success(MockWeatherService.sampleTemperature)),
            battery: MockBatteryService(),
            healthDebounceNanoseconds: 0
        )
    }
}
