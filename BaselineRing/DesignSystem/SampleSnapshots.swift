import Foundation
import BaselineCore

/// Hand-built snapshots for SwiftUI previews and the component gallery.
/// They are illustrations, not health data, and they are all marked `isExample`.
/// Scores here are typed in, not computed, so they never stand in for BaselineCore's math.
enum SampleScenario: String, CaseIterable, Identifiable {
    case offBaseline
    case clear
    case learning
    case stale
    case empty

    var id: String { rawValue }

    var title: String {
        switch self {
        case .offBaseline: "Off baseline"
        case .clear: "All clear"
        case .learning: "Still learning"
        case .stale: "Old data"
        case .empty: "First launch"
        }
    }
}

extension BaselineSnapshot {
    static func sample(_ scenario: SampleScenario, now: Date = .now) -> BaselineSnapshot {
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: now)
        let yesterday = calendar.date(byAdding: .day, value: -1, to: today) ?? today

        switch scenario {
        case .empty:
            return .empty

        case .offBaseline:
            return BaselineSnapshot(
                updatedAt: now.addingTimeInterval(-20 * 60),
                isExample: true,
                overall: .high,
                metrics: [
                    reading(.hrv, .high, 41, today, mean: 55, sd: 4, z: -3.5),
                    reading(.rhr, .warn, 61, today, mean: 58, sd: 1.25, z: 2.4),
                    reading(.sleep, .warn, 6.2, yesterday, mean: 7.4, sd: 0.55, z: -2.1),
                    reading(.steps, .clear, 8_420, yesterday, mean: 9_050, sd: 980, z: -0.6)
                ],
                topAlertSentence: "Your HRV is 41 ms, about 3.5σ below your 21-day average of 55 ms. That breaks your usual range.",
                readiness: ReadinessScore(
                    score: 63,
                    confidence: .medium,
                    contributions: [
                        part("HRV", -3.5, -9.6),
                        part("Resting HR", 2.4, -5.4),
                        part("Time asleep", -2.1, -3.2),
                        part("Activity load", -0.6, 0.8)
                    ],
                    explanation: "Readiness 63.",
                    spokenLine: "Readiness is 63 out of 100."
                ),
                sleepScore: SleepScore(
                    score: 68,
                    confidence: .medium,
                    usedStages: true,
                    contributions: [
                        part("Time asleep", -2.1, -6.0),
                        part("Deep sleep", -0.4, -1.1),
                        part("REM sleep", 0.6, 1.3),
                        part("Efficiency", 0.2, 0.2)
                    ],
                    explanation: "Sleep 68."
                ),
                activityLoad: ActivityLoad(
                    value: 58,
                    stepsComponent: 0.93,
                    energyComponent: 0.78,
                    zoneComponent: 0.5,
                    explanation: "Activity load 58 from 8420 steps, 410 kcal active, 15 min with heart rate in a working range."
                ),
                patternChange: .quiet
            )

        case .clear, .stale:
            let updated = scenario == .stale
                ? (calendar.date(byAdding: .day, value: -2, to: now) ?? now)
                : now.addingTimeInterval(-45 * 60)
            let day = calendar.startOfDay(for: updated)
            let night = calendar.date(byAdding: .day, value: -1, to: day) ?? day
            return BaselineSnapshot(
                updatedAt: updated,
                isExample: true,
                overall: .clear,
                metrics: [
                    reading(.hrv, .clear, 57, day, mean: 55, sd: 4, z: 0.5),
                    reading(.rhr, .clear, 57, day, mean: 58, sd: 1.25, z: -0.8),
                    reading(.sleep, .clear, 7.6, night, mean: 7.4, sd: 0.55, z: 0.4),
                    reading(.steps, .clear, 9_840, night, mean: 9_050, sd: 980, z: 0.8)
                ],
                topAlertSentence: nil,
                readiness: ReadinessScore(
                    score: 83,
                    confidence: .high,
                    contributions: [
                        part("HRV", 0.5, 1.6),
                        part("Resting HR", -0.8, 1.9),
                        part("Time asleep", 0.4, 0.6),
                        part("Activity load", 0.8, -1.2)
                    ],
                    explanation: "Readiness 83.",
                    spokenLine: "Readiness is 83 out of 100."
                ),
                sleepScore: SleepScore(
                    score: 86,
                    confidence: .high,
                    usedStages: true,
                    contributions: [
                        part("Time asleep", 0.4, 1.1),
                        part("Deep sleep", 0.7, 1.9),
                        part("REM sleep", 0.2, 0.5),
                        part("Efficiency", 0.3, 0.3)
                    ],
                    explanation: "Sleep 86."
                ),
                activityLoad: ActivityLoad(
                    value: 71,
                    stepsComponent: 1.09,
                    energyComponent: 1.04,
                    zoneComponent: 1.2,
                    explanation: "Activity load 71 from 9840 steps, 540 kcal active, 36 min with heart rate in a working range."
                ),
                patternChange: .quiet
            )

        case .learning:
            let needed = BaselineParameters.defaultMinimumSampleCount
            return BaselineSnapshot(
                updatedAt: now.addingTimeInterval(-10 * 60),
                isExample: true,
                overall: .learning,
                metrics: [
                    learning(.hrv, 52, today, days: 4),
                    learning(.rhr, 60, today, days: 4),
                    learning(.sleep, 7.1, yesterday, days: 3),
                    learning(.steps, 6_900, yesterday, days: 3)
                ],
                topAlertSentence: nil,
                readiness: ReadinessScore(
                    score: nil,
                    confidence: .low,
                    contributions: [
                        missing("HRV", "HRV isn’t in this number (4 of \(needed) days)."),
                        missing("Resting HR", "Resting HR isn’t in this number (4 of \(needed) days)."),
                        missing("Time asleep", "Time asleep isn’t in this number (3 of \(needed) days)."),
                        missing("Activity", "Yesterday’s activity load isn’t in this number yet (3 of \(needed) days).")
                    ],
                    explanation: "Not enough data for a readiness number.",
                    spokenLine: "Not enough data for a readiness number."
                ),
                sleepScore: SleepScore(
                    score: nil,
                    confidence: .low,
                    usedStages: false,
                    contributions: [missing("Time asleep", "Sleep score needs \(needed) nights. You have 3.")],
                    explanation: "Not enough nights yet."
                ),
                activityLoad: nil,
                patternChange: nil
            )
        }
    }

    private static func reading(
        _ metric: MetricKind,
        _ status: BaselineStatus,
        _ observed: Double,
        _ day: Date,
        mean: Double,
        sd: Double,
        z: Double
    ) -> MetricSnapshot {
        MetricSnapshot(
            metric: metric,
            status: status,
            observed: observed,
            observedDay: day,
            mean: mean,
            stddev: sd,
            zScore: z,
            sampleCount: 21,
            sentence: status == .clear ? nil : AlertCopy.message(metric: metric, value: observed, mean: mean, zScore: z, windowDays: 21)
        )
    }

    private static func learning(_ metric: MetricKind, _ observed: Double, _ day: Date, days: Int) -> MetricSnapshot {
        MetricSnapshot(
            metric: metric,
            status: .learning,
            observed: observed,
            observedDay: day,
            mean: nil,
            stddev: nil,
            zScore: nil,
            sampleCount: days,
            sentence: nil
        )
    }

    private static func part(_ name: String, _ z: Double, _ points: Double) -> ScoreContribution {
        let text = "\(name) \(String(format: "%+.1fσ", z)) moved this by \(String(format: "%+.0f", points.rounded())) points."
        return ScoreContribution(name: name, zScore: z, points: points, included: true, detail: text)
    }

    private static func missing(_ name: String, _ detail: String) -> ScoreContribution {
        ScoreContribution(name: name, zScore: nil, points: 0, included: false, detail: detail)
    }
}
