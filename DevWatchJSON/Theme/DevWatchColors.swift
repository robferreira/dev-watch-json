import DevWatchCore
import Foundation
import SwiftUI

struct DevWatchColors: Equatable {
    var editorBackground: Color
    var headerBackground: Color
    var headerText: Color
    var currentLine: Color
    var border: Color
    var accent: Color
    var lineNumber: Color
    var guide: Color
    var propertyName: Color
    var string: Color
    var timeValue: Color
    var number: Color
    var keyword: Color
    var punctuation: Color

    static let dark = DevWatchColors(DevWatchPalette.dark)
    static let light = DevWatchColors(DevWatchPalette.light)

    init(_ palette: EditorPalette) {
        editorBackground = Color(devWatch: palette.editorBackground)
        headerBackground = Color(devWatch: palette.headerBackground)
        headerText = Color(devWatch: palette.headerText)
        currentLine = Color(devWatch: palette.currentLine)
        border = Color(devWatch: palette.border)
        accent = Color(devWatch: palette.accent)
        lineNumber = Color(devWatch: palette.lineNumber)
        guide = Color(devWatch: palette.guide)
        propertyName = Color(devWatch: palette.propertyName)
        string = Color(devWatch: palette.string)
        timeValue = Color(devWatch: palette.timeValue)
        number = Color(devWatch: palette.number)
        keyword = Color(devWatch: palette.keyword)
        punctuation = Color(devWatch: palette.punctuation)
    }
}

private struct DevWatchColorsKey: EnvironmentKey {
    static let defaultValue = DevWatchColors.dark
}

extension EnvironmentValues {
    var devWatchColors: DevWatchColors {
        get { self[DevWatchColorsKey.self] }
        set { self[DevWatchColorsKey.self] = newValue }
    }
}

extension Color {
    init(devWatch rgb: DevWatchRGB) {
        self.init(red: rgb.red, green: rgb.green, blue: rgb.blue)
    }
}
