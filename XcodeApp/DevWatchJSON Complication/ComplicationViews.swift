import DevWatchCore
import SwiftUI
import WidgetKit

struct ComplicationEntryView: View {
    @Environment(\.widgetFamily) private var family
    var entry: StatusEntry

    var body: some View {
        switch family {
        case .accessoryInline:
            InlineStatusView(snapshot: entry.snapshot)
        case .accessoryCircular:
            CircularStepsView(snapshot: entry.snapshot)
        case .accessoryCorner:
            CornerStepsView(snapshot: entry.snapshot)
        default:
            RectangularJSONView(snapshot: entry.snapshot)
        }
    }
}

struct ComplicationBackground: View {
    @Environment(\.widgetFamily) private var family
    @Environment(\.widgetRenderingMode) private var renderingMode

    var body: some View {
        if family == .accessoryRectangular, renderingMode == .fullColor {
            LinearGradient(
                colors: [
                    Color(red: 0.102, green: 0.114, blue: 0.137),
                    Color(red: 0.027, green: 0.031, blue: 0.039)
                ],
                startPoint: .top,
                endPoint: .bottom
            )
        } else {
            AccessoryWidgetBackground()
        }
    }
}

/// Seis linhas quando o slot alcança. Quatro linhas quando não alcança.
/// A hora não entra aqui: o mostrador Modular desenha a hora.
struct RectangularJSONView: View {
    var snapshot: ComplicationSnapshot

    var body: some View {
        ViewThatFits {
            RectangularDocument(snapshot: snapshot, style: .full(lineNumbers: true, bar: true))
            RectangularDocument(snapshot: snapshot, style: .full(lineNumbers: true, bar: false))
            RectangularDocument(snapshot: snapshot, style: .dense(bar: true))
            RectangularDocument(snapshot: snapshot, style: .dense(bar: false))
            RectangularDocument(snapshot: snapshot, style: .full(lineNumbers: false, bar: false))
            RectangularDocument(snapshot: snapshot, style: .compact(tight: false))
            RectangularDocument(snapshot: snapshot, style: .compact(tight: true))
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(spoken(snapshot))
    }
}

enum RectangularStyle {
    case full(lineNumbers: Bool, bar: Bool)
    /// Documento completo com números de linha em 9 pt e entrelinha justa,
    /// para as seis linhas caberem nos 69 pt do slot de 40 mm.
    case dense(bar: Bool)
    case compact(tight: Bool)

    var showsBar: Bool {
        switch self {
        case let .full(_, bar), let .dense(bar):
            return bar
        case .compact:
            return false
        }
    }

    var showsLineNumbers: Bool {
        switch self {
        case let .full(lineNumbers, _):
            return lineNumbers
        case .dense:
            return true
        case .compact:
            return false
        }
    }

    var showsBraces: Bool {
        if case .compact = self {
            return false
        }
        return true
    }

    var fontSize: CGFloat {
        switch self {
        case .full:
            return 10
        case .dense:
            return 9
        case let .compact(tight):
            return tight ? 10 : 11
        }
    }

    var lineSpacing: CGFloat {
        switch self {
        case .full, .dense:
            return 0
        case let .compact(tight):
            return tight ? 0 : 1
        }
    }

    var font: Font {
        let base = Font.system(size: fontSize, weight: .semibold, design: .monospaced)
        if case .dense = self {
            return base.leading(.tight)
        }
        return base
    }
}

struct RectangularDocument: View {
    @Environment(\.widgetRenderingMode) private var renderingMode
    var snapshot: ComplicationSnapshot
    var style: RectangularStyle

    var body: some View {
        VStack(alignment: .leading, spacing: style.showsBar ? 2 : 0) {
            if style.showsBar {
                Rectangle()
                    .fill(tone(DevWatchPalette.dark.accent, prominent: true))
                    .frame(maxWidth: .infinity)
                    .frame(height: 2)
                    .widgetAccentable()
            }
            HStack(alignment: .top, spacing: 4) {
                if style.showsLineNumbers {
                    VStack(alignment: .trailing, spacing: style.lineSpacing) {
                        ForEach(lines) { line in
                            Text("\(line.number)")
                                .foregroundStyle(tone(DevWatchPalette.dark.lineNumber, prominent: false))
                        }
                    }
                }
                VStack(alignment: .leading, spacing: style.lineSpacing) {
                    ForEach(lines) { line in
                        codeLine(line)
                    }
                }
                .padding(.leading, style.showsLineNumbers ? 4 : 0)
                .overlay(alignment: .leading) {
                    if style.showsLineNumbers {
                        Rectangle()
                            .fill(tone(DevWatchPalette.dark.guide, prominent: false))
                            .frame(width: 1)
                    }
                }
            }
            .padding(.horizontal, 4)
        }
        .font(style.font)
    }

    private var lines: [JSONLine] {
        switch style {
        case .full, .dense:
            return [
                .brace("{", number: 1),
                .property("date", snapshot.displayedDate, role: .date, number: 2, comma: true),
                .property("steps", snapshot.displayedSteps, role: .steps, number: 3, comma: true),
                .property("weather", snapshot.displayedWeather, role: .weather, number: 4, comma: true),
                .property("battery", snapshot.displayedBattery, role: .battery, number: 5, comma: false),
                .brace("}", number: 6),
            ]
        case .compact:
            return [
                .property("date", snapshot.displayedDate, role: .date, number: 1, comma: true),
                .property("steps", snapshot.displayedSteps, role: .steps, number: 2, comma: true),
                .property("weather", snapshot.displayedWeather, role: .weather, number: 3, comma: true),
                .property("battery", snapshot.displayedBattery, role: .battery, number: 4, comma: false),
            ]
        }
    }

    private func codeLine(_ line: JSONLine) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: 0) {
            if let brace = line.brace {
                Text(brace)
                    .foregroundStyle(tone(DevWatchPalette.dark.string, prominent: true))
                    .widgetAccentable()
            } else if let key = line.key, let value = line.value, let role = line.role {
                if style.showsBraces {
                    Text("  ")
                }
                Text("\"\(key)\"")
                    .foregroundStyle(tone(DevWatchPalette.dark.propertyName, prominent: false))
                Text(": ")
                    .foregroundStyle(tone(DevWatchPalette.dark.punctuation, prominent: false))
                token(value, role: role)
                if line.comma {
                    Text(",")
                        .foregroundStyle(tone(DevWatchPalette.dark.punctuation, prominent: false))
                }
            }
        }
        .lineLimit(1)
    }

    @ViewBuilder
    private func token(_ value: ComplicationValue, role: JSONLine.Role) -> some View {
        switch (role, value) {
        case (.steps, let .number(number)):
            Text(String(number))
                .foregroundStyle(tone(DevWatchPalette.dark.timeValue, prominent: true))
                .widgetAccentable()
        case (.steps, let .string(text)):
            Text(text)
                .foregroundStyle(tone(DevWatchPalette.dark.timeValue, prominent: true))
                .widgetAccentable()
        case (.date, let .string(text)), (.weather, let .string(text)):
            quoted(text, color: DevWatchPalette.dark.string)
        case (.battery, let .string(text)):
            quoted(text, color: DevWatchPalette.dark.timeValue)
        default:
            Text("null")
                .foregroundStyle(tone(DevWatchPalette.dark.keyword, prominent: true))
                .widgetAccentable()
        }
    }

    private func quoted(_ text: String, color: DevWatchRGB) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: 0) {
            Text("\"")
            Text(escaped(text))
            Text("\"")
        }
        .foregroundStyle(tone(color, prominent: true))
        .widgetAccentable()
    }

    /// No modo colorido, as cores do editor. Quando o mostrador tinge a
    /// complicação, o sistema ignora essas cores e o contraste fica no peso.
    private func tone(_ rgb: DevWatchRGB, prominent: Bool) -> Color {
        guard renderingMode == .fullColor else {
            return prominent ? .primary : .primary.opacity(0.82)
        }
        return Color(devWatch: rgb)
    }

    private func escaped(_ text: String) -> String {
        text
            .replacingOccurrences(of: "\\", with: "\\\\")
            .replacingOccurrences(of: "\"", with: "\\\"")
    }
}

private struct JSONLine: Identifiable {
    enum Role {
        case steps
        case weather
        case battery
        case date
    }

    let number: Int
    let brace: String?
    let key: String?
    let value: ComplicationValue?
    let role: Role?
    let comma: Bool
    var id: Int { number }

    static func brace(_ text: String, number: Int) -> JSONLine {
        JSONLine(number: number, brace: text, key: nil, value: nil, role: nil, comma: false)
    }

    static func property(
        _ key: String,
        _ value: ComplicationValue,
        role: Role,
        number: Int,
        comma: Bool
    ) -> JSONLine {
        JSONLine(number: number, brace: nil, key: key, value: value, role: role, comma: comma)
    }
}

struct InlineStatusView: View {
    var snapshot: ComplicationSnapshot

    var body: some View {
        Text("\(snapshot.displayedDate.plainText) · \(snapshot.displayedSteps.plainText) · \(snapshot.displayedWeather.plainText) · \(snapshot.displayedBattery.plainText)")
            .font(.system(.body, design: .monospaced))
    }
}

struct CircularStepsView: View {
    var snapshot: ComplicationSnapshot

    var body: some View {
        VStack(spacing: 0) {
            Text(snapshot.displayedSteps.plainText)
                .font(.system(size: 12, weight: .semibold, design: .monospaced))
                .minimumScaleFactor(0.5)
                .lineLimit(1)
            Text("steps")
                .font(.system(size: 8, weight: .medium, design: .monospaced))
        }
        .widgetAccentable()
    }
}

struct CornerStepsView: View {
    var snapshot: ComplicationSnapshot

    var body: some View {
        Text(snapshot.displayedSteps.plainText)
            .font(.system(.body, design: .monospaced))
            .widgetLabel {
                Text("steps")
            }
    }
}

struct LogoComplicationView: View {
    @Environment(\.widgetRenderingMode) private var renderingMode

    var body: some View {
        Text("</>")
            .font(.system(size: 15, weight: .bold, design: .monospaced))
            .minimumScaleFactor(0.6)
            .lineLimit(1)
            .foregroundStyle(renderingMode == .fullColor ? Color(devWatch: DevWatchPalette.dark.accent) : .primary)
            .widgetAccentable()
            .accessibilityLabel("DevWatch JSON")
    }
}

private func spoken(_ snapshot: ComplicationSnapshot) -> String {
    "data \(snapshot.displayedDate.plainText), passos \(snapshot.displayedSteps.plainText), clima \(snapshot.displayedWeather.plainText), bateria \(snapshot.displayedBattery.plainText)"
}

private extension Color {
    init(devWatch rgb: DevWatchRGB) {
        self.init(red: rgb.red, green: rgb.green, blue: rgb.blue)
    }
}
