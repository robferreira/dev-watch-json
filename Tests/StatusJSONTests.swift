import XCTest
@testable import DevWatchCore

final class StatusJSONTests: XCTestCase {
    func testStepsStayIntegersWithoutQuotes() {
        let token = StatusJSON.stepsToken(.available(8241))
        XCTAssertEqual(token, .number(8241))
        XCTAssertEqual(token.sourceText, "8241")
        XCTAssertFalse(token.sourceText.contains("\""))

        if case let .number(value) = token {
            XCTAssertEqual(value, 8241)
        } else {
            XCTFail("passos precisam ser número")
        }
    }

    func testZeroStepsAreANumberAndMissingStepsAreNull() {
        XCTAssertEqual(StatusJSON.stepsToken(.available(0)), .number(0))
        XCTAssertEqual(StatusJSON.stepsToken(.loading), .null)
        XCTAssertEqual(StatusJSON.stepsToken(.unavailable(.permissionDenied)), .null)
        XCTAssertEqual(StatusJSON.stepsToken(.unavailable(.failed)).sourceText, "null")
    }

    func testWeatherStaysAStringIncludingFallback() {
        XCTAssertEqual(StatusJSON.weatherToken(.available("23°C")).sourceText, "\"23°C\"")
        XCTAssertEqual(StatusJSON.weatherToken(.unavailable(.network)).sourceText, "\"--\"")
        XCTAssertEqual(StatusJSON.weatherToken(.unavailable(.permissionDenied)).sourceText, "\"--\"")
        XCTAssertEqual(StatusJSON.weatherToken(.loading).sourceText, "\"--\"")
    }

    func testBatteryStringKeepsPercentAndUnknownIsNull() {
        let token = StatusJSON.batteryToken(.available("78%"))
        XCTAssertEqual(token.sourceText, "\"78%\"")
        XCTAssertTrue(token.sourceText.contains("%"))
        XCTAssertEqual(StatusJSON.batteryToken(.unavailable(.unknown)), .null)
        XCTAssertEqual(StatusJSON.batteryToken(.loading), .null)
    }
}

final class DevWatchPaletteTests: XCTestCase {
    func testRequiredBackgroundsMatchTheDarkTheme() {
        let palette = DevWatchPalette.dark
        XCTAssertEqual(palette.editorBackground.hex, "1B1E24")
        XCTAssertEqual(palette.headerBackground.hex, "23262E")
        XCTAssertEqual(palette.propertyName.hex, "4FD0E8")
        XCTAssertEqual(palette.string.hex, "E8C547")
        XCTAssertEqual(palette.timeValue.hex, "B5F04A")
        XCTAssertEqual(palette.number.hex, "C678DD")
        XCTAssertEqual(palette.punctuation.hex, "E8E8E8")
    }

    func testLightThemeKeepsRolesReadableOnPaper() {
        let palette = DevWatchPalette.light
        XCTAssertEqual(palette.editorBackground.hex, "F6F3EC")
        XCTAssertEqual(palette.headerBackground.hex, "EBE6DC")
        XCTAssertEqual(palette.propertyName.hex, "0C7490")
        XCTAssertEqual(palette.string.hex, "8A6410")
        XCTAssertEqual(palette.timeValue.hex, "2E7A14")
        XCTAssertEqual(palette.number.hex, "8530A0")
        XCTAssertEqual(palette.punctuation.hex, "2A2E35")
        XCTAssertNotEqual(palette.editorBackground, DevWatchPalette.dark.editorBackground)
    }
}
