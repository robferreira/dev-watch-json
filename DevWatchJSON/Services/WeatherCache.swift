import Foundation

/// Cache local da temperatura. A validade padrão é 30 minutos.
@MainActor
public final class WeatherCache {
    private struct Payload: Codable {
        var temperatureText: String
        var fetchedAt: Date
        var attribution: String?
    }

    public struct Entry: Equatable, Sendable {
        public var temperatureText: String
        public var attribution: String?
    }

    private let ttl: TimeInterval
    private let defaults: UserDefaults
    private let key: String

    public init(
        ttl: TimeInterval = 30 * 60,
        defaults: UserDefaults = .standard,
        key: String = "devwatch.weather.cache.v1"
    ) {
        self.ttl = ttl
        self.defaults = defaults
        self.key = key
    }

    public func load(now: Date) -> Entry? {
        guard
            let data = defaults.data(forKey: key),
            let payload = try? JSONDecoder().decode(Payload.self, from: data),
            now.timeIntervalSince(payload.fetchedAt) < ttl
        else {
            return nil
        }
        return Entry(temperatureText: payload.temperatureText, attribution: payload.attribution)
    }

    public func save(_ temperatureText: String, at date: Date, attribution: String? = nil) {
        let payload = Payload(
            temperatureText: temperatureText,
            fetchedAt: date,
            attribution: attribution
        )
        guard let data = try? JSONEncoder().encode(payload) else {
            return
        }
        defaults.set(data, forKey: key)
    }

    func clear() {
        defaults.removeObject(forKey: key)
    }
}
