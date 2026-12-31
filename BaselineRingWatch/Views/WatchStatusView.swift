import SwiftUI
import BaselineCore

struct WatchStatusView: View {
    @State private var snapshot: BaselineSnapshot
    private let isPreview: Bool

    /// Pass a snapshot only from previews; the app reads the shared store.
    init(snapshot: BaselineSnapshot? = nil) {
        _snapshot = State(initialValue: snapshot ?? SnapshotStore.load() ?? .empty)
        isPreview = snapshot != nil
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 10) {
                WatchScoreRing(score: snapshot.readiness?.score)
                    .frame(width: 108, height: 108)
                statusLine
                freshness
                LazyVGrid(columns: [GridItem(.flexible(), spacing: 6), GridItem(.flexible(), spacing: 6)], spacing: 6) {
                    ForEach(snapshot.metrics) { tile($0) }
                }
                .padding(.top, 4)
                Text(AlertCopy.headline(for: snapshot))
                    .font(.caption2)
                    .foregroundStyle(WatchTheme.mintSoft)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .fixedSize(horizontal: false, vertical: true)
                Text(AlertCopy.footer)
                    .font(.system(size: 11))
                    .foregroundStyle(.secondary)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
        }
        .navigationTitle("Baseline")
        .containerBackground(WatchTheme.forest.gradient, for: .navigation)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button {
                    WatchSessionClient.shared.requestLatest()
                    if let stored = SnapshotStore.load() {
                        snapshot = stored
                    }
                } label: {
                    Image(systemName: "arrow.clockwise")
                }
                .accessibilityLabel("Refresh")
            }
        }
        .onAppear {
            guard !isPreview else { return }
            WatchSessionClient.shared.activate()
            WatchSessionClient.shared.onSnapshot = { updated in
                snapshot = updated
            }
            if let stored = SnapshotStore.load() {
                snapshot = stored
            }
        }
    }

    private var statusLine: some View {
        HStack(spacing: 5) {
            Circle()
                .fill(WatchTheme.status(snapshot.overall))
                .frame(width: 6, height: 6)
            Text(snapshot.overall.label)
        }
        .font(.caption.weight(.semibold))
        .foregroundStyle(WatchTheme.status(snapshot.overall))
    }

    /// Says when the numbers are from, so an old result never reads as today's.
    @ViewBuilder
    private var freshness: some View {
        if snapshot.updatedAt != .distantPast {
            Text(freshnessText)
                .font(.system(size: 11, design: .monospaced))
                .foregroundStyle(snapshot.watchIsStale ? WatchTheme.status(.warn) : WatchTheme.mintSoft)
        }
    }

    private var freshnessText: String {
        if snapshot.watchIsStale {
            return "From " + snapshot.updatedAt.formatted(.dateTime.month(.abbreviated).day())
        }
        return "Updated " + snapshot.updatedAt.formatted(.relative(presentation: .named))
    }

    private func tile(_ reading: MetricSnapshot) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            HStack(spacing: 4) {
                Image(systemName: WatchTheme.symbol(reading.metric))
                Spacer(minLength: 0)
                Circle()
                    .fill(WatchTheme.status(reading.status))
                    .frame(width: 6, height: 6)
            }
            .font(.caption2)
            .foregroundStyle(WatchTheme.mint)
            Text(valueText(reading))
                .font(.system(.headline, design: .rounded).monospacedDigit())
                .lineLimit(1)
                .minimumScaleFactor(0.7)
            Text(reading.metric.displayName)
                .font(.system(size: 11))
                .foregroundStyle(WatchTheme.mintSoft)
                .lineLimit(1)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(8)
        .background(Color.white.opacity(0.08), in: RoundedRectangle(cornerRadius: 12, style: .continuous))
        .accessibilityElement(children: .combine)
    }

    private func valueText(_ reading: MetricSnapshot) -> String {
        guard let value = reading.observed else { return "–" }
        if reading.metric == .steps {
            return Int(value.rounded()).formatted()
        }
        return reading.metric.formatWithUnit(value)
    }
}

#if DEBUG
#Preview("Watch · off baseline") {
    NavigationStack {
        WatchStatusView(snapshot: WatchPreviewData.offBaseline)
    }
}

#Preview("Watch · old data") {
    NavigationStack {
        WatchStatusView(snapshot: WatchPreviewData.stale)
    }
}

enum WatchPreviewData {
    static var offBaseline: BaselineSnapshot { make(updated: .now.addingTimeInterval(-20 * 60), readiness: 63, overall: .high) }
    static var stale: BaselineSnapshot { make(updated: .now.addingTimeInterval(-2 * 86_400), readiness: 83, overall: .clear) }

    private static func make(updated: Date, readiness: Int, overall: BaselineStatus) -> BaselineSnapshot {
        func reading(_ metric: MetricKind, _ status: BaselineStatus, _ value: Double, _ mean: Double) -> MetricSnapshot {
            MetricSnapshot(metric: metric, status: status, observed: value, observedDay: updated, mean: mean,
                           stddev: nil, zScore: nil, sampleCount: 21, sentence: nil)
        }
        let flagged = overall != .clear
        return BaselineSnapshot(
            updatedAt: updated,
            isExample: true,
            overall: overall,
            metrics: [
                reading(.hrv, flagged ? .high : .clear, flagged ? 41 : 57, 55),
                reading(.rhr, flagged ? .warn : .clear, flagged ? 61 : 57, 58),
                reading(.sleep, flagged ? .warn : .clear, flagged ? 6.2 : 7.6, 7.4),
                reading(.steps, .clear, flagged ? 8_420 : 9_840, 9_050)
            ],
            topAlertSentence: flagged ? "Your HRV is 41 ms, about 3.5σ below your 21-day average of 55 ms." : nil,
            readiness: ReadinessScore(score: readiness, confidence: .medium, contributions: [],
                                      explanation: "Readiness \(readiness).", spokenLine: "Readiness is \(readiness) out of 100.")
        )
    }
}
#endif
