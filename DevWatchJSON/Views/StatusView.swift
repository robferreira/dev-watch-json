import DevWatchCore
import SwiftUI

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

    var body: some View {
        TimelineView(.everyMinute) { context in
            VStack(spacing: 0) {
                header
                ViewThatFits {
                    jsonDocument(metrics: .large)
                    jsonDocument(metrics: .medium)
                    jsonDocument(metrics: .compact)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                attribution
                Spacer(minLength: 0)
            }
            .padding(.top, 4)
            .onAppear {
                viewModel.handleMinuteTick(context.date)
            }
            .onValueChange(of: context.date) { newDate in
                viewModel.handleMinuteTick(newDate)
            }
        }
        .environment(\.devWatchColors, colors)
        .background(colors.editorBackground.ignoresSafeArea())
        .persistentSystemOverlays(.hidden)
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

    private var header: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(spacing: 4) {
                Text("<>")
                    .font(DevWatchTypography.code(11, weight: .bold))
                    .foregroundStyle(colors.accent)
                Text("status.json")
                    .font(DevWatchTypography.header)
                    .foregroundStyle(colors.headerText)
                    .lineLimit(1)
                    .accessibilityAddTraits(.isHeader)
                    .accessibilityLabel("status.json")
                Spacer(minLength: 4)
                Circle()
                    .fill(colors.lineNumber)
                    .frame(width: 3, height: 3)
                    .accessibilityHidden(true)
                Text("···")
                    .font(DevWatchTypography.code(11, weight: .bold))
                    .foregroundStyle(colors.lineNumber)
                    .padding(.leading, 2)
                    .contentShape(Rectangle())
                    .onTapGesture(perform: toggleAppearance)
                    .accessibilityAddTraits(.isButton)
                    .accessibilityLabel(appearance == .light ? "Tema claro" : "Tema escuro")
                    .accessibilityHint("Alterna entre tema escuro e tema claro")
            }
            .padding(.horizontal, 4)
            .padding(.top, 2)
            .padding(.bottom, 1)
            Rectangle()
                .fill(colors.accent)
                .frame(width: 74, height: 2)
                .padding(.leading, 2)
                .accessibilityHidden(true)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(colors.headerBackground)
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
                .padding(.top, 1)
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
            TimeRowView(line: 3, time: status.time, metrics: metrics)
            JSONRowView(
                line: 4,
                name: "steps",
                token: StatusJSON.stepsToken(status.steps),
                showsComma: true,
                metrics: metrics
            )
            JSONWeatherOpenRow(line: 5, metrics: metrics)
            JSONRowView(
                line: 6,
                name: "temp",
                token: StatusJSON.weatherToken(status.weather),
                showsComma: false,
                metrics: metrics,
                mark: .guide,
                nestLevel: 1
            )
            JSONBraceView(line: 7, symbol: "}", metrics: metrics, indented: true, showsComma: true)
            JSONRowView(
                line: 8,
                name: "battery",
                token: StatusJSON.batteryToken(status.battery),
                showsComma: false,
                metrics: metrics
            )
            JSONBraceView(line: 9, symbol: "}", metrics: metrics)
        }
        .fixedSize(horizontal: true, vertical: true)
        .padding(.leading, 1)
        .padding(.trailing, 2)
        .overlay(alignment: .topLeading) {
            Rectangle()
                .fill(colors.lineNumber.opacity(0.85))
                .frame(width: 1)
                .padding(.leading, 1 + metrics.gutter + (metrics.codeGap - 1) / 2)
                .padding(.vertical, 1)
        }
    }
}

#Preview {
    StatusView(viewModel: AppDependencies.preview())
}
