import SwiftData
import SwiftUI
import BaselineCore

/// Screens the simulator can open straight to with `--open-screen <name>`,
/// so portfolio screenshots can be taken without tapping. See scripts/portfolio-screenshots.sh.
enum AppRoute: String, Hashable, CaseIterable {
    case readiness
    case sleep
    case activity
    case hrv
    case restingHR = "resting-hr"
    case sleepSignal = "sleep-signal"
    case steps
    case alerts
    case journal
    case settings
    case gallery
}

struct RootView: View {
    var storageNote: String?
    @State private var model = AppModel()
    @State private var path: [AppRoute] = []
    @Environment(\.modelContext) private var context

    var body: some View {
        NavigationStack(path: $path) {
            TodayView()
                .navigationDestination(for: AppRoute.self) { route in
                    screen(for: route)
                }
        }
        .environment(model)
        .tint(Theme.accent)
        .task {
            model.storageNote = storageNote
            await model.bootstrap(context: context)
            #if DEBUG && targetEnvironment(simulator)
            let arguments = ProcessInfo.processInfo.arguments
            if arguments.contains("--load-example-pattern") {
                await model.refresh(context: context, source: .example)
            }
            if let index = arguments.firstIndex(of: "--open-screen"),
               arguments.indices.contains(index + 1),
               let route = AppRoute(rawValue: arguments[index + 1]) {
                path = [route]
            }
            #endif
        }
    }

    @ViewBuilder
    private func screen(for route: AppRoute) -> some View {
        switch route {
        case .readiness: ReadinessDetailView()
        case .sleep: SleepDetailView()
        case .activity: ActivityDetailView()
        case .hrv: MetricDetailView(metric: .hrv)
        case .restingHR: MetricDetailView(metric: .rhr)
        case .sleepSignal: MetricDetailView(metric: .sleep)
        case .steps: MetricDetailView(metric: .steps)
        case .alerts: AlertsView()
        case .journal: JournalView()
        case .settings: SettingsView()
        case .gallery: ComponentGalleryView()
        }
    }
}
