#if DEBUG
import SwiftData
import SwiftUI
import BaselineCore

/// Gives SwiftUI previews an `AppModel` with a sample snapshot and an in-memory store
/// seeded with the built-in example series, so charts and lists have something to draw.
@MainActor
enum PreviewHost {
    static let container: ModelContainer = {
        let container: ModelContainer
        do {
            container = try ModelContainerFactory.makeMemoryContainer()
        } catch {
            fatalError("Preview store failed: \(error)")
        }
        let context = container.mainContext
        for row in StubHealthReader.examplePattern() {
            context.insert(DailyMetric(day: row.day, metric: row.metric, value: row.value, sampleCount: row.sampleCount))
        }
        let today = Calendar.current.startOfDay(for: .now)
        let yesterday = Calendar.current.date(byAdding: .day, value: -1, to: today) ?? today
        context.insert(AnomalyAlert(
            metric: .hrv, day: today, observed: 41, baselineMean: 55, zScore: -3.5, severity: .high,
            message: AlertCopy.message(metric: .hrv, value: 41, mean: 55, zScore: -3.5, windowDays: 21)
        ))
        context.insert(AnomalyAlert(
            metric: .rhr, day: today, observed: 61, baselineMean: 58, zScore: 2.4, severity: .warn,
            message: AlertCopy.message(metric: .rhr, value: 61, mean: 58, zScore: 2.4, windowDays: 21)
        ))
        context.insert(AnomalyAlert(
            metric: .sleep, day: yesterday, observed: 6.2, baselineMean: 7.4, zScore: -2.1, severity: .warn,
            message: AlertCopy.message(metric: .sleep, value: 6.2, mean: 7.4, zScore: -2.1, windowDays: 21),
            acknowledged: true
        ))
        context.insert(DayTag(day: yesterday, kind: .lateMeal))
        context.insert(DayTag(day: today, kind: .travel))
        try? context.save()
        return container
    }()

    static func model(_ scenario: SampleScenario) -> AppModel {
        let model = AppModel()
        model.snapshot = .sample(scenario)
        return model
    }
}

extension View {
    /// Wraps a screen in a navigation stack with sample data for previews.
    @MainActor
    func previewHost(_ scenario: SampleScenario = .offBaseline) -> some View {
        NavigationStack { self }
            .environment(PreviewHost.model(scenario))
            .modelContainer(PreviewHost.container)
    }
}
#endif
