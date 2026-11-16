import XCTest
@testable import DevWatchCore

@MainActor
final class WeatherCacheTests: XCTestCase {
    private var suiteName = ""
    private var defaults: UserDefaults!

    override func setUp() {
        super.setUp()
        suiteName = "devwatch.tests.\(UUID().uuidString)"
        defaults = UserDefaults(suiteName: suiteName)
        XCTAssertNotNil(defaults)
    }

    override func tearDown() {
        defaults.removePersistentDomain(forName: suiteName)
        super.tearDown()
    }

    func testReturnsTemperatureInsideTheTTL() {
        let cache = WeatherCache(ttl: 1800, defaults: defaults, key: "weather")
        let now = Date(timeIntervalSince1970: 1_763_301_600)
        cache.save("23°C", at: now)

        XCTAssertEqual(cache.load(now: now.addingTimeInterval(1799))?.temperatureText, "23°C")
        XCTAssertNil(cache.load(now: now.addingTimeInterval(1800)))
    }

    func testLaterSaveReplacesTheCachedTemperature() {
        let cache = WeatherCache(ttl: 1800, defaults: defaults, key: "weather")
        let now = Date(timeIntervalSince1970: 1_763_301_600)
        cache.save("23°C", at: now)
        cache.save("19°C", at: now.addingTimeInterval(10))

        XCTAssertEqual(cache.load(now: now.addingTimeInterval(20))?.temperatureText, "19°C")
    }

    func testCorruptCacheIsIgnored() {
        defaults.set(Data("não é json".utf8), forKey: "weather")
        let cache = WeatherCache(ttl: 1800, defaults: defaults, key: "weather")
        XCTAssertNil(cache.load(now: Date()))
    }
}
