import Foundation

struct DevWatchRGB: Equatable, Sendable {
    var red: Double
    var green: Double
    var blue: Double

    var hex: String {
        [red, green, blue]
            .map { channel in
                String(format: "%02X", Int((channel * 255).rounded()))
            }
            .joined()
    }
}

enum EditorAppearance: String, Sendable {
    case dark
    case light

    static let storageKey = "devwatch.appearance.v1"
}

/// Papéis de cor do editor. O tema claro escurece ciano, dourado, verde e roxo
/// para continuarem legíveis no papel claro.
struct EditorPalette: Equatable, Sendable {
    var editorBackground: DevWatchRGB
    var headerBackground: DevWatchRGB
    var headerText: DevWatchRGB
    var currentLine: DevWatchRGB
    var border: DevWatchRGB
    var accent: DevWatchRGB
    var foreground: DevWatchRGB
    var lineNumber: DevWatchRGB
    var guide: DevWatchRGB
    var propertyName: DevWatchRGB
    var string: DevWatchRGB
    var timeValue: DevWatchRGB
    var number: DevWatchRGB
    var keyword: DevWatchRGB
    var punctuation: DevWatchRGB
}

enum DevWatchPalette {
    static let dark = EditorPalette(
        editorBackground: rgb(0x1B, 0x1E, 0x24),
        headerBackground: rgb(0x23, 0x26, 0x2E),
        headerText: rgb(0xD4, 0xD4, 0xD4),
        currentLine: rgb(0x2A, 0x2D, 0x2E),
        border: rgb(0x3C, 0x3C, 0x3C),
        accent: rgb(0x3C, 0x9A, 0xE8),
        foreground: rgb(0xE8, 0xE8, 0xE8),
        lineNumber: rgb(0x6E, 0x76, 0x81),
        guide: rgb(0x4A, 0x51, 0x60),
        propertyName: rgb(0x4F, 0xD0, 0xE8),
        string: rgb(0xE8, 0xC5, 0x47),
        timeValue: rgb(0xB5, 0xF0, 0x4A),
        number: rgb(0xC6, 0x78, 0xDD),
        keyword: rgb(0x7A, 0xA2, 0xF7),
        punctuation: rgb(0xE8, 0xE8, 0xE8)
    )

    static let light = EditorPalette(
        editorBackground: rgb(0xF6, 0xF3, 0xEC),
        headerBackground: rgb(0xEB, 0xE6, 0xDC),
        headerText: rgb(0x2A, 0x2E, 0x35),
        currentLine: rgb(0xE3, 0xDD, 0xD2),
        border: rgb(0xD2, 0xCB, 0xBF),
        accent: rgb(0x1C, 0x6A, 0xAD),
        foreground: rgb(0x2A, 0x2E, 0x35),
        lineNumber: rgb(0x7C, 0x77, 0x6E),
        guide: rgb(0xC8, 0xC1, 0xB4),
        propertyName: rgb(0x0C, 0x74, 0x90),
        string: rgb(0x8A, 0x64, 0x10),
        timeValue: rgb(0x2E, 0x7A, 0x14),
        number: rgb(0x85, 0x30, 0xA0),
        keyword: rgb(0x35, 0x58, 0xB0),
        punctuation: rgb(0x2A, 0x2E, 0x35)
    )

    private static func rgb(_ red: Int, _ green: Int, _ blue: Int) -> DevWatchRGB {
        DevWatchRGB(
            red: Double(red) / 255,
            green: Double(green) / 255,
            blue: Double(blue) / 255
        )
    }
}
