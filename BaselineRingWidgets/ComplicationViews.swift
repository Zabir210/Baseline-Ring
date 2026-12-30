import WidgetKit
import SwiftUI
import BaselineCore

struct BaselineComplication: Widget {
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: "com.zabir.baselinering.status", provider: ComplicationTimelineProvider()) { entry in
            ComplicationView(entry: entry)
        }
        .configurationDisplayName("Baseline")
        .description("Personal baseline status. Not a diagnosis.")
        .supportedFamilies([
            .accessoryCircular,
            .accessoryCorner,
            .accessoryInline,
            .accessoryRectangular
        ])
    }
}

struct ComplicationView: View {
    var entry: ComplicationEntry
    @Environment(\.widgetFamily) private var family

    private var snapshot: BaselineSnapshot { entry.snapshot }
    private var score: Int? { snapshot.readiness?.score }

    /// Snapshot computed on an earlier day than this timeline entry.
    private var isStale: Bool {
        snapshot.updatedAt != .distantPast && !Calendar.current.isDate(snapshot.updatedAt, inSameDayAs: entry.date)
    }

    private var staleDay: String {
        snapshot.updatedAt.formatted(.dateTime.month(.abbreviated).day())
    }

    var body: some View {
        content
            .containerBackground(.clear, for: .widget)
    }

    @ViewBuilder
    private var content: some View {
        switch family {
        case .accessoryCorner:
            Text(snapshot.readinessComplicationText)
                .font(.system(.title3, design: .rounded).weight(.semibold))
                .foregroundStyle(tint)
                .widgetCurvesContent()
                .widgetLabel {
                    if let score {
                        Gauge(value: Double(score), in: 0...100) {
                            Text("Readiness")
                        }
                        .tint(tint)
                    } else {
                        Text("Readiness")
                    }
                }
        case .accessoryInline:
            Text(isStale ? "\(readinessInline) · \(staleDay)" : readinessInline)
        case .accessoryRectangular:
            VStack(alignment: .leading, spacing: 1) {
                HStack(spacing: 4) {
                    Image(systemName: "circle.circle")
                    Text(isStale ? "BASELINE · " + staleDay : "BASELINE")
                }
                .font(.system(size: 11, weight: .semibold, design: .monospaced))
                .foregroundStyle(isStale ? Color.orange : Color.secondary)
                .widgetAccentable()
                HStack(alignment: .firstTextBaseline, spacing: 4) {
                    Text(score.map { String($0) } ?? "–")
                        .font(.system(.title3, design: .rounded).weight(.semibold).monospacedDigit())
                        .foregroundStyle(tint)
                    Text("readiness")
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                }
                Text(subline)
                    .font(.caption2)
                    .lineLimit(2)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        default:
            if let score {
                Gauge(value: Double(score), in: 0...100) {
                    Text("RDY")
                } currentValueLabel: {
                    Text("\(score)")
                        .font(.system(.body, design: .rounded).weight(.semibold))
                }
                .gaugeStyle(.accessoryCircular)
                .tint(tint)
                .widgetLabel("Readiness")
            } else {
                ZStack {
                    AccessoryWidgetBackground()
                    Text("–")
                        .font(.headline)
                }
                .widgetLabel("Readiness")
            }
        }
    }

    private var readinessInline: String {
        if let score {
            return "Readiness \(score)"
        }
        return "Readiness –"
    }

    /// One short line under the number: the flagged signal if there is one, else the overall status.
    private var subline: String {
        if !snapshot.hasBeenWritten { return "Open the app to set up" }
        if let flagged = snapshot.drivingMetric, let value = flagged.observed, let mean = flagged.mean {
            return "\(flagged.metric.displayName) \(flagged.metric.formatWithUnit(value)) vs usual \(flagged.metric.formatWithUnit(mean))"
        }
        return snapshot.overall.label
    }

    private var tint: Color {
        guard let score else { return .gray }
        if score >= 70 { return Color(red: 127 / 255, green: 216 / 255, blue: 164 / 255) }
        if score >= 50 { return Color(red: 242 / 255, green: 182 / 255, blue: 107 / 255) }
        return Color(red: 240 / 255, green: 140 / 255, blue: 130 / 255)
    }
}

#if DEBUG
private enum ComplicationPreviewData {
    static func entry(score: Int?, daysOld: Int = 0) -> ComplicationEntry {
        let updated = Date.now.addingTimeInterval(Double(-daysOld) * 86_400 - 1_200)
        let status: BaselineStatus
        if let score {
            status = score < 70 ? .high : .clear
        } else {
            status = .learning
        }
        let hrv = MetricSnapshot(metric: .hrv, status: status,
                                 observed: 41, observedDay: updated, mean: 55, stddev: 4, zScore: -3.5,
                                 sampleCount: 21, sentence: nil)
        let snapshot = BaselineSnapshot(
            updatedAt: updated,
            isExample: true,
            overall: hrv.status,
            metrics: [hrv],
            topAlertSentence: nil,
            readiness: ReadinessScore(score: score, confidence: .medium, contributions: [],
                                      explanation: "", spokenLine: "")
        )
        return ComplicationEntry(date: .now, snapshot: snapshot)
    }
}

#Preview("Rectangular", as: .accessoryRectangular) {
    BaselineComplication()
} timeline: {
    ComplicationPreviewData.entry(score: 63)
    ComplicationPreviewData.entry(score: 83, daysOld: 2)
}

#Preview("Circular", as: .accessoryCircular) {
    BaselineComplication()
} timeline: {
    ComplicationPreviewData.entry(score: 83)
    ComplicationPreviewData.entry(score: 63)
    ComplicationPreviewData.entry(score: nil)
}

#Preview("Corner", as: .accessoryCorner) {
    BaselineComplication()
} timeline: {
    ComplicationPreviewData.entry(score: 63)
}

#Preview("Inline", as: .accessoryInline) {
    BaselineComplication()
} timeline: {
    ComplicationPreviewData.entry(score: 83, daysOld: 2)
}
#endif
