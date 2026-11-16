import SwiftUI

enum DevWatchTypography {
    static let header = Font.system(size: 11, weight: .medium, design: .monospaced)
    static let attribution = Font.system(size: 8, weight: .regular, design: .monospaced)

    static func code(_ size: CGFloat, weight: Font.Weight = .regular) -> Font {
        .system(size: size, weight: weight, design: .monospaced)
    }
}
