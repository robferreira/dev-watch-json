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

/// Três linhas no slot retangular. A hora fica no mostrador.
/// O tamanho maior entra quando a altura alcança; o menor preserva o respiro no 40 mm.
struct RectangularJSONView: View {
    @Environment(\.widgetRenderingMode) private var renderingMode
    var snapshot: ComplicationSnapshot

    var body: some View {
        ViewThatFits(in: .vertical) {
            editor(size: 11, spacing: 3, bar: 3)
            editor(size: 10, spacing: 2, bar: 2)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(spoken(snapshot))
    }

    private func editor(size: CGFloat, spacing: CGFloat, bar: CGFloat) -> some View {
        VStack(alignment: .leading, spacing: spacing) {
            Rectangle()
                .fill(tone(DevWatchPalette.dark.accent, prominent: true))
                .frame(maxWidth: .infinity)
                .frame(height: bar)
                .widgetAccentable()
            VStack(alignment: .leading, spacing: spacing) {
                jsonLine(prefix: "{ ", key: "steps", value: snapshot.displayedSteps, suffix: ",", tint: DevWatchPalette.dark.timeValue)
                jsonLine(prefix: "  ", key: "weather", value: snapshot.displayedWeather, suffix: ",", tint: DevWatchPalette.dark.string)
                jsonLine(prefix: "  ", key: "battery", value: snapshot.displayedBattery, suffix: " }", tint: DevWatchPalette.dark.timeValue)
            }
            .padding(.horizontal, 4)
        }
        .font(.system(size: size, weight: .semibold, design: .monospaced))
    }

    private func jsonLine(
        prefix: String,
        key: String,
        value: ComplicationValue,
        suffix: String,
        tint: DevWatchRGB
    ) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: 0) {
            Text(prefix)
                .foregroundStyle(tone(DevWatchPalette.dark.punctuation, prominent: false))
            Text("\"\(key)\"")
                .foregroundStyle(tone(DevWatchPalette.dark.propertyName, prominent: false))
            Text(": ")
                .foregroundStyle(tone(DevWatchPalette.dark.punctuation, prominent: false))
            literal(value, tint: tint)
                .widgetAccentable()
            Text(suffix)
                .foregroundStyle(tone(DevWatchPalette.dark.punctuation, prominent: false))
        }
        .lineLimit(1)
        .minimumScaleFactor(0.85)
    }

    @ViewBuilder
    private func literal(_ value: ComplicationValue, tint: DevWatchRGB) -> some View {
        switch value {
        case .pending, .null:
            Text("null")
                .foregroundStyle(tone(DevWatchPalette.dark.keyword, prominent: true))
        case let .string(text):
            HStack(alignment: .firstTextBaseline, spacing: 0) {
                Text("\"")
                    .foregroundStyle(tone(DevWatchPalette.dark.punctuation, prominent: false))
                Text(escaped(text))
                    .foregroundStyle(tone(tint, prominent: true))
                Text("\"")
                    .foregroundStyle(tone(DevWatchPalette.dark.punctuation, prominent: false))
            }
        }
    }

    /// No modo colorido, as cores do editor. No modo tingido pelo mostrador,
    /// o sistema descarta a cor própria: o valor fica em primeiro plano e a
    /// pontuação um pouco mais baixa, para a linha continuar legível.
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

struct InlineStatusView: View {
    var snapshot: ComplicationSnapshot

    var body: some View {
        Text("\(snapshot.displayedSteps.plainText) · \(snapshot.displayedWeather.plainText) · \(snapshot.displayedBattery.plainText)")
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

private func spoken(_ snapshot: ComplicationSnapshot) -> String {
    "passos \(snapshot.displayedSteps.plainText), clima \(snapshot.displayedWeather.plainText), bateria \(snapshot.displayedBattery.plainText)"
}

private extension Color {
    init(devWatch rgb: DevWatchRGB) {
        self.init(red: rgb.red, green: rgb.green, blue: rgb.blue)
    }
}
