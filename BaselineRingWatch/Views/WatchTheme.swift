import SwiftUI
import BaselineCore

/// Watch copy of the phone design tokens. The watch is always dark, so these are the dark values.
/// Keep in step with BaselineRing/DesignSystem/Theme.swift.
enum WatchTheme {
    static let forest = Color(red: 14 / 255, green: 42 / 255, blue: 33 / 255)
    static let forestDeep = Color(red: 11 / 255, green: 53 / 255, blue: 40 / 255)
    static let mint = Color(red: 184 / 255, green: 232 / 255, blue: 201 / 255)
    static let mintSoft = mint.opacity(0.72)

    static func status(_ status: BaselineStatus) -> Color {
        switch status {
        case .clear: Color(red: 127 / 255, green: 216 / 255, blue: 164 / 255)
        case .learning: Color(red: 147 / 255, green: 167 / 255, blue: 159 / 255)
        case .info: Color(red: 141 / 255, green: 185 / 255, blue: 234 / 255)
        case .warn: Color(red: 242 / 255, green: 182 / 255, blue: 107 / 255)
        case .high: Color(red: 240 / 255, green: 140 / 255, blue: 130 / 255)
        }
    }

    /// Same bands as the phone: 70 and up, 50–69, under 50.
    static func scoreTint(_ score: Int?) -> Color {
        guard let score else { return status(.learning) }
        if score >= 70 { return status(.clear) }
        if score >= 50 { return status(.warn) }
        return status(.high)
    }

    static func symbol(_ metric: MetricKind) -> String {
        switch metric {
        case .hrv: "waveform.path.ecg"
        case .rhr: "heart"
        case .sleep: "moon.zzz"
        case .steps: "figure.walk"
        }
    }
}

/// Readiness ring for the watch.
struct WatchScoreRing: View {
    var score: Int?
    var lineWidth: CGFloat = 9

    private var progress: Double { Double(min(max(score ?? 0, 0), 100)) / 100 }

    var body: some View {
        ZStack {
            Circle()
                .stroke(Color.white.opacity(0.12), lineWidth: lineWidth)
            Circle()
                .trim(from: 0, to: progress)
                .stroke(WatchTheme.scoreTint(score), style: StrokeStyle(lineWidth: lineWidth, lineCap: .round))
                .rotationEffect(.degrees(-90))
            VStack(spacing: 0) {
                Text(score.map { String($0) } ?? "–")
                    .font(.system(.title, design: .rounded).weight(.semibold).monospacedDigit())
                Text("READINESS")
                    .font(.system(size: 9, weight: .semibold, design: .monospaced))
                    .foregroundStyle(WatchTheme.mintSoft)
            }
            .minimumScaleFactor(0.6)
            .lineLimit(1)
            .padding(lineWidth)
        }
        .padding(lineWidth / 2)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Readiness")
        .accessibilityValue(score.map { String($0) + " out of 100" } ?? "Not enough data")
    }
}

extension BaselineSnapshot {
    /// True when the snapshot was computed on an earlier day than today.
    var watchIsStale: Bool {
        updatedAt != .distantPast && !Calendar.current.isDateInToday(updatedAt)
    }
}
