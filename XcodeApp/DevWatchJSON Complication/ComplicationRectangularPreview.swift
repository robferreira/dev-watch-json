import DevWatchCore
import SwiftUI
import WidgetKit

/// Medidas da complicação retangular no Apple Watch de 40 mm.
/// Human Interface Guidelines: imagem grande sem título, 162×69 pt;
/// com título, 150×47 pt. O raio de canto do slot é 4 pt.
/// A hora do mostrador Modular fica fora desse retângulo.
enum RectangularComplicationMetrics {
    static let widthWithoutTitle: CGFloat = 162
    static let heightWithoutTitle: CGFloat = 69
    static let widthWithTitle: CGFloat = 150
    static let heightWithTitle: CGFloat = 47
    static let cornerRadius: CGFloat = 4
}

/// Prévia de layout. Os números da amostra não são uma leitura do relógio.
struct ComplicationLayoutComparison: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("Prévia de layout. Não é a leitura do relógio.")
                .font(.caption)
            Text("A hora fica no mostrador, acima deste slot.")
                .font(.caption2)
                .foregroundStyle(.secondary)
            labeledSlot(
                "162×69 colorido, escolha automática",
                width: RectangularComplicationMetrics.widthWithoutTitle,
                height: RectangularComplicationMetrics.heightWithoutTitle,
                mode: .fullColor
            ) {
                RectangularJSONView(snapshot: .sample)
            }
            labeledSlot(
                "162×69 colorido, seis linhas",
                width: RectangularComplicationMetrics.widthWithoutTitle,
                height: RectangularComplicationMetrics.heightWithoutTitle,
                mode: .fullColor
            ) {
                RectangularDocument(snapshot: .sample, style: .full(lineNumbers: true, bar: true))
            }
            labeledSlot(
                "162×69 colorido, seis linhas em 9 pt",
                width: RectangularComplicationMetrics.widthWithoutTitle,
                height: RectangularComplicationMetrics.heightWithoutTitle,
                mode: .fullColor
            ) {
                RectangularDocument(snapshot: .sample, style: .dense(bar: true))
            }
            labeledSlot(
                "162×69 colorido, quatro propriedades",
                width: RectangularComplicationMetrics.widthWithoutTitle,
                height: RectangularComplicationMetrics.heightWithoutTitle,
                mode: .fullColor
            ) {
                RectangularDocument(snapshot: .sample, style: .compact(tight: false))
            }
            labeledSlot(
                "162×69 tingido pelo sistema",
                width: RectangularComplicationMetrics.widthWithoutTitle,
                height: RectangularComplicationMetrics.heightWithoutTitle,
                mode: .accented
            ) {
                RectangularJSONView(snapshot: .sample)
            }
            labeledSlot(
                "150×47 com título, escolha automática",
                width: RectangularComplicationMetrics.widthWithTitle,
                height: RectangularComplicationMetrics.heightWithTitle,
                mode: .fullColor
            ) {
                RectangularJSONView(snapshot: .sample)
            }
        }
        .padding()
    }

    private func labeledSlot<Content: View>(
        _ title: String,
        width: CGFloat,
        height: CGFloat,
        mode: WidgetRenderingMode,
        @ViewBuilder content: () -> Content
    ) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(title)
                .font(.caption2)
            content()
                .environment(\.widgetRenderingMode, mode)
                .frame(width: width, height: height, alignment: .topLeading)
                .background(slotBackground(mode))
                .clipShape(RoundedRectangle(cornerRadius: RectangularComplicationMetrics.cornerRadius))
        }
    }

    @ViewBuilder
    private func slotBackground(_ mode: WidgetRenderingMode) -> some View {
        if mode == .fullColor {
            LinearGradient(
                colors: [
                    Color(red: 0.102, green: 0.114, blue: 0.137),
                    Color(red: 0.027, green: 0.031, blue: 0.039)
                ],
                startPoint: .top,
                endPoint: .bottom
            )
        } else {
            Color.black
        }
    }
}

#Preview("Layouts 40 mm") {
    ComplicationLayoutComparison()
}

#Preview("Família retangular", as: .accessoryRectangular) {
    DevWatchStatusWidget()
} timeline: {
    StatusEntry(date: .now, snapshot: .sample)
}

#Preview("Logo circular", as: .accessoryCircular) {
    DevWatchLogoWidget()
} timeline: {
    LogoEntry(date: .now)
}
