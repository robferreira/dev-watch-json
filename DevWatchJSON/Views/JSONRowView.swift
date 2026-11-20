import DevWatchCore
import SwiftUI

enum JSONIndentMark {
    case none
    case expanded
    case guide
}

struct FoldChevron: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: rect.minX, y: rect.minY))
        path.addLine(to: CGPoint(x: rect.midX, y: rect.maxY))
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.minY))
        return path
    }
}

struct JSONBraceView: View {
    let line: Int
    let symbol: String
    let metrics: JSONMetrics
    var indented = false
    var showsComma = false
    @Environment(\.devWatchColors) private var colors

    var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: 0) {
            LineNumberText(line: line, metrics: metrics)
            if indented {
                IndentSlot(mark: .none, metrics: metrics)
            }
            Text(symbol)
                .font(DevWatchTypography.code(metrics.code))
                .foregroundStyle(colors.string)
            if showsComma {
                Text(",")
                    .font(DevWatchTypography.code(metrics.code))
                    .foregroundStyle(colors.punctuation)
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(symbol == "{" ? "Início do JSON" : "Fim do JSON")
    }
}

struct JSONRowView: View {
    let line: Int
    let name: String
    let token: JSONToken
    var showsComma: Bool
    let metrics: JSONMetrics
    var mark: JSONIndentMark = .none
    var nestLevel = 0
    var emphasizesValue = false
    var stringColor: Color?
    @Environment(\.devWatchColors) private var colors

    var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: 0) {
            LineNumberText(line: line, metrics: metrics)
            IndentMarks(mark: mark, nestLevel: nestLevel, metrics: metrics)
            propertyName
            Text(":")
                .font(codeFont)
                .foregroundStyle(colors.punctuation)
            Text(" ")
                .font(codeFont)
            value
            if showsComma {
                Text(",")
                    .font(codeFont)
                    .foregroundStyle(colors.punctuation)
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(name): \(token.sourceText)")
    }

    private var codeFont: Font {
        DevWatchTypography.code(metrics.code)
    }

    private var propertyName: some View {
        HStack(spacing: 0) {
            Text("\"")
            Text(name)
            Text("\"")
        }
        .font(codeFont)
        .foregroundStyle(colors.propertyName)
    }

    @ViewBuilder
    private var value: some View {
        switch token {
        case let .string(text):
            let font = emphasizesValue ? timeFont : codeFont
            HStack(spacing: 0) {
                Text("\"")
                Text(text)
                    .monospacedDigit()
                Text("\"")
            }
            .font(font)
            .foregroundStyle(emphasizesValue ? colors.timeValue : (stringColor ?? colors.string))
        case let .number(number):
            Text(String(number))
                .font(codeFont)
                .monospacedDigit()
                .foregroundStyle(colors.timeValue)
        case .null:
            Text("null")
                .font(codeFont)
                .foregroundStyle(colors.keyword)
        }
    }

    private var timeFont: Font {
        DevWatchTypography.code(metrics.time, weight: .bold)
    }
}

struct JSONWeatherOpenRow: View {
    let line: Int
    let metrics: JSONMetrics
    @Environment(\.devWatchColors) private var colors

    var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: 0) {
            LineNumberText(line: line, metrics: metrics)
            IndentMarks(mark: .expanded, nestLevel: 0, metrics: metrics)
            HStack(spacing: 0) {
                Text("\"")
                Text("weather")
                Text("\"")
            }
            .font(DevWatchTypography.code(metrics.code))
            .foregroundStyle(colors.propertyName)
            Text(": {")
                .font(DevWatchTypography.code(metrics.code))
                .foregroundStyle(colors.punctuation)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("weather, objeto")
    }
}

struct LineNumberText: View {
    let line: Int
    let metrics: JSONMetrics
    @Environment(\.devWatchColors) private var colors

    var body: some View {
        Text("\(line)")
            .font(DevWatchTypography.code(metrics.lineNumber))
            .foregroundStyle(colors.lineNumber)
            .frame(width: metrics.gutter, alignment: .trailing)
            .padding(.trailing, metrics.codeGap)
    }
}

struct IndentMarks: View {
    let mark: JSONIndentMark
    let nestLevel: Int
    let metrics: JSONMetrics

    var body: some View {
        HStack(spacing: 0) {
            IndentSlot(mark: mark, metrics: metrics)
            if nestLevel > 0 {
                ForEach(0..<nestLevel, id: \.self) { _ in
                    IndentSlot(mark: .none, metrics: metrics)
                }
            }
        }
    }
}

struct IndentSlot: View {
    let mark: JSONIndentMark
    let metrics: JSONMetrics
    @Environment(\.devWatchColors) private var colors

    var body: some View {
        let width = metrics.code * 1.15
        ZStack {
            switch mark {
            case .none:
                Color.clear
            case .expanded:
                FoldChevron()
                    .stroke(colors.lineNumber, style: StrokeStyle(lineWidth: 1, lineCap: .round, lineJoin: .round))
                    .frame(width: metrics.code * 0.42, height: metrics.code * 0.26)
            case .guide:
                Rectangle()
                    .fill(colors.guide)
                    .frame(width: 1, height: metrics.code + 4)
            }
        }
        .frame(width: width, height: metrics.code + 2)
    }
}
