import SwiftUI
import BaselineCore

/// Headline copy for the Body Brief card. Reads the snapshot only; no scoring here.
enum BriefCopy {
    static func title(for snapshot: BaselineSnapshot) -> String {
        if !snapshot.hasBeenWritten { return "Start with a baseline." }
        if let pattern = activePattern(snapshot) { return pattern.headline + "." }
        switch snapshot.overall {
        case .clear:
            return "Close to your usual."
        case .learning:
            return "Getting to know your rhythm."
        case .info, .warn, .high:
            if let metric = snapshot.drivingMetric, let observed = metric.observed, let mean = metric.mean {
                return "\(metric.metric.longName.capitalizedFirst) is \(observed < mean ? "below" : "above") your usual."
            }
            return "A change worth a look."
        }
    }

    static func detail(for snapshot: BaselineSnapshot) -> String {
        if !snapshot.hasBeenWritten {
            return "Connect Apple Health to see what your recent sleep, movement and heart data say about you."
        }
        if let pattern = activePattern(snapshot) {
            return "Resting heart rate and HRV have both been off your usual range for \(pattern.dayCount) days in a row."
        }
        switch snapshot.overall {
        case .clear:
            return "Every signal we can compare is inside your personal range."
        case .learning:
            return "Readings show up before scores do. Each signal needs about \(BaselineParameters.defaultMinimumSampleCount) days to set its own baseline."
        case .info, .warn, .high:
            if let reading = snapshot.drivingMetric, let value = reading.observed, let mean = reading.mean {
                return "Latest \(reading.metric.display(value)) against a usual \(reading.metric.display(mean)). Tap a signal for the full picture."
            }
            return "At least one signal is outside your usual range. Tap a signal for context."
        }
    }

    private static func activePattern(_ snapshot: BaselineSnapshot) -> PatternChangeSignal? {
        guard let signal = snapshot.patternChange, signal.isActive else { return nil }
        return signal
    }
}

private extension String {
    var capitalizedFirst: String {
        prefix(1).uppercased() + dropFirst()
    }
}

/// The signature card at the top of Today: body figure, the four signals, one headline, one status.
struct BodyBriefCard: View {
    var snapshot: BaselineSnapshot
    var isRefreshing = false
    /// Off in the component gallery so tapping a badge doesn't open live data.
    var linksEnabled = true

    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        VStack(alignment: .leading, spacing: Space.m) {
            HStack(spacing: Space.xs) {
                Eyebrow("Body brief", systemImage: "waveform.path", color: Theme.mint)
                Spacer(minLength: 0)
                if isRefreshing {
                    ProgressView()
                        .tint(Theme.mint)
                        .accessibilityLabel("Refreshing")
                } else if snapshot.hasBeenWritten {
                    Text("Updated \(snapshot.freshnessText)")
                        .font(.caption2.monospaced())
                        .foregroundStyle(snapshot.isStale ? Theme.statusOnSignature(.warn) : Theme.mintSoft)
                }
            }
            bodyMap
            Text(BriefCopy.title(for: snapshot))
                .font(TypeScale.title)
                .foregroundStyle(Color.white)
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityAddTraits(.isHeader)
            Text(BriefCopy.detail(for: snapshot))
                .font(TypeScale.body)
                .foregroundStyle(Color.white.opacity(0.8))
                .fixedSize(horizontal: false, vertical: true)
            if snapshot.hasBeenWritten {
                HStack(spacing: Space.xs) {
                    StatusPill(status: snapshot.overall, onSignature: true)
                    if snapshot.isExample {
                        StatusPill(status: .info, text: "Sample data", onSignature: true)
                    }
                }
            }
        }
        .padding(Space.l)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background { Theme.signatureGradient }
        .overlay(alignment: .topTrailing) {
            ContourMark()
                .stroke(Theme.mint.opacity(0.12), lineWidth: 1)
                .frame(width: 138, height: 120)
                .clipped()
                .allowsHitTesting(false)
                .accessibilityHidden(true)
        }
        .clipShape(RoundedRectangle(cornerRadius: Radius.card + 4, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: Radius.card + 4, style: .continuous)
                .strokeBorder(Theme.mint.opacity(0.12))
                .allowsHitTesting(false)
        }
        .shadow(color: Theme.forest.opacity(0.18), radius: 18, y: 8)
    }

    private func reading(_ kind: MetricKind) -> MetricSnapshot {
        snapshot.metrics.first { $0.metric == kind } ?? .learning(kind)
    }

    private var bodyMap: some View {
        ViewThatFits(in: .horizontal) {
            if !typeSize.isAccessibilitySize {
                HStack(spacing: Space.xs) {
                    VStack(spacing: Space.l) { badge(.hrv); badge(.rhr) }
                        .frame(minWidth: 96, maxWidth: 132)
                    BodyFigure()
                        .frame(minWidth: 70, idealWidth: 96, maxWidth: 118)
                        .frame(height: 196)
                        .layoutPriority(1)
                    VStack(spacing: Space.l) { badge(.sleep); badge(.steps) }
                        .frame(minWidth: 96, maxWidth: 132)
                }
                .frame(maxWidth: .infinity)
            }
            VStack(spacing: Space.s) {
                BodyFigure()
                    .frame(width: 100, height: 170)
                VStack(spacing: Space.xs) {
                    badge(.hrv)
                    badge(.rhr)
                    badge(.sleep)
                    badge(.steps)
                }
            }
            .frame(maxWidth: .infinity)
        }
    }

    /// Each badge opens its own signal. (Before, HRV and "Baseline HRV" both opened HRV.)
    @ViewBuilder
    private func badge(_ kind: MetricKind) -> some View {
        if linksEnabled {
            NavigationLink {
                MetricDetailView(metric: kind)
            } label: {
                SignalBadge(reading: reading(kind))
            }
            .buttonStyle(.plain)
        } else {
            SignalBadge(reading: reading(kind))
        }
    }
}

#if DEBUG
#Preview("Body Brief") {
    NavigationStack {
        ScrollView {
            VStack(spacing: Space.l) {
                ForEach(SampleScenario.allCases) { scenario in
                    BodyBriefCard(snapshot: .sample(scenario), linksEnabled: false)
                }
            }
            .padding()
        }
        .screenBackground()
    }
}
#endif
