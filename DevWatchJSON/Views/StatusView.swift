import DevWatchCore
import SwiftUI

/// A hora fica com o watchOS: o sistema desenha o relógio no canto superior
/// direito e o logo entra na barra superior, ao lado dele.
struct StatusView: View {
    @ObservedObject var viewModel: WatchStatusViewModel
    @Environment(\.scenePhase) private var scenePhase
    @AppStorage(EditorAppearance.storageKey) private var appearanceRaw = EditorAppearance.dark.rawValue

    private var appearance: EditorAppearance {
        EditorAppearance(rawValue: appearanceRaw) ?? .dark
    }

    private var colors: DevWatchColors {
        appearance == .light ? .light : .dark
    }

    private var screenBackground: Color {
        appearance == .light
            ? Color(red: 0.914, green: 0.894, blue: 0.855)
            : .black
    }

    private var cardBackground: Color {
        appearance == .light
            ? Color(red: 0.965, green: 0.953, blue: 0.925)
            : Color(red: 0.059, green: 0.071, blue: 0.094)
    }

    private var cardBorder: Color {
        appearance == .light
            ? Color(red: 0.824, green: 0.796, blue: 0.749)
            : Color(red: 0.122, green: 0.141, blue: 0.176)
    }

    private var logoTileBackground: Color {
        appearance == .light
            ? Color(red: 0.867, green: 0.839, blue: 0.792)
            : Color(red: 0.106, green: 0.122, blue: 0.153)
    }

    var body: some View {
        NavigationStack {
            TimelineView(.everyMinute) { context in
                VStack(spacing: 0) {
                    accentBar
                    editorCard
                    attribution
                }
                .padding(.horizontal, 1)
                .onAppear {
                    viewModel.handleMinuteTick(context.date)
                }
                .onValueChange(of: context.date) { newDate in
                    viewModel.handleMinuteTick(newDate)
                }
            }
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    logoTile
                }
            }
            .containerBackground(screenBackground, for: .navigation)
        }
        .environment(\.devWatchColors, colors)
        .task {
            await viewModel.onAppear()
        }
        .onDisappear {
            viewModel.onDisappear()
        }
        .onValueChange(of: scenePhase) { phase in
            viewModel.handleScenePhase(isActive: phase == .active)
        }
    }

    private var logoTile: some View {
        Text("</>")
            .font(DevWatchTypography.code(12, weight: .bold))
            .foregroundStyle(colors.accent)
            .frame(width: 28, height: 28)
            .background(logoTileBackground, in: RoundedRectangle(cornerRadius: 8, style: .continuous))
            .contentShape(Rectangle())
            .onTapGesture(perform: toggleAppearance)
            .accessibilityAddTraits(.isButton)
            .accessibilityLabel(appearance == .light ? "Tema claro" : "Tema escuro")
            .accessibilityHint("Alterna entre tema escuro e tema claro")
    }

    private var accentBar: some View {
        GeometryReader { proxy in
            ZStack(alignment: .leading) {
                Capsule()
                    .fill(colors.guide)
                Capsule()
                    .fill(colors.accent)
                    .frame(width: proxy.size.width * 0.34)
            }
        }
        .frame(height: 2)
        .padding(.top, 2)
        .padding(.bottom, 5)
        .accessibilityHidden(true)
    }

    private var editorCard: some View {
        ViewThatFits {
            jsonDocument(metrics: .large)
            jsonDocument(metrics: .medium)
            jsonDocument(metrics: .compact)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .padding(.vertical, 4)
        .padding(.horizontal, 3)
        .background(cardBackground, in: RoundedRectangle(cornerRadius: 10, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: 10, style: .continuous)
                .stroke(cardBorder, lineWidth: 1)
        }
    }

    private func toggleAppearance() {
        appearanceRaw = (appearance == .dark ? EditorAppearance.light : .dark).rawValue
    }

    @ViewBuilder
    private var attribution: some View {
        if let attribution = viewModel.status.weatherAttribution, !attribution.isEmpty {
            Text(attribution)
                .font(DevWatchTypography.attribution)
                .foregroundStyle(colors.lineNumber)
                .lineLimit(1)
                .minimumScaleFactor(0.5)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, 4)
                .padding(.top, 2)
        }
    }

    private func jsonDocument(metrics: JSONMetrics) -> some View {
        let status = viewModel.status
        return VStack(alignment: .leading, spacing: 2) {
            JSONBraceView(line: 1, symbol: "{", metrics: metrics)
            JSONRowView(
                line: 2,
                name: "date",
                token: .string(status.date),
                showsComma: true,
                metrics: metrics
            )
            JSONRowView(
                line: 3,
                name: "steps",
                token: StatusJSON.stepsToken(status.steps),
                showsComma: true,
                metrics: metrics
            )
            JSONRowView(
                line: 4,
                name: "weather",
                token: StatusJSON.weatherToken(status.weather),
                showsComma: true,
                metrics: metrics
            )
            JSONRowView(
                line: 5,
                name: "battery",
                token: StatusJSON.batteryToken(status.battery),
                showsComma: false,
                metrics: metrics,
                stringColor: colors.timeValue
            )
            JSONBraceView(line: 6, symbol: "}", metrics: metrics)
        }
        .fixedSize(horizontal: true, vertical: true)
        .overlay(alignment: .topLeading) {
            Rectangle()
                .fill(colors.lineNumber.opacity(0.6))
                .frame(width: 1)
                .padding(.leading, metrics.gutter + (metrics.codeGap - 1) / 2)
                .padding(.vertical, 1)
        }
    }
}

#Preview {
    StatusView(viewModel: AppDependencies.preview())
}
