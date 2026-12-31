import SwiftUI
import BaselineCore

// MARK: - Card surface

struct CardStyle: ViewModifier {
    var padding: CGFloat = Space.m
    var radius: CGFloat = Radius.card

    func body(content: Content) -> some View {
        content
            .padding(padding)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background {
                RoundedRectangle(cornerRadius: radius, style: .continuous)
                    .fill(Theme.surface)
            }
            .overlay {
                RoundedRectangle(cornerRadius: radius, style: .continuous)
                    .strokeBorder(Theme.hairline)
                    .allowsHitTesting(false)
            }
            .contentShape(RoundedRectangle(cornerRadius: radius, style: .continuous))
    }
}

extension View {
    /// White (light) or deep green (dark) card with a hairline outline.
    func cardStyle(padding: CGFloat = Space.m, radius: CGFloat = Radius.card) -> some View {
        modifier(CardStyle(padding: padding, radius: radius))
    }

    /// Full-bleed screen background.
    func screenBackground() -> some View {
        background { Theme.canvas.ignoresSafeArea() }
    }

    /// Styles a `List` or `Form` to sit on the app canvas with card-colored rows.
    func themedList() -> some View {
        self
            .scrollContentBackground(.hidden)
            .background { Theme.canvas.ignoresSafeArea() }
            .tint(Theme.accent)
    }
}

// MARK: - Labels

/// Small uppercase label that sits above a heading or a value.
struct Eyebrow: View {
    var text: String
    var systemImage: String? = nil
    var color: Color = Theme.accent

    init(_ text: String, systemImage: String? = nil, color: Color = Theme.accent) {
        self.text = text
        self.systemImage = systemImage
        self.color = color
    }

    var body: some View {
        HStack(spacing: 6) {
            if let systemImage {
                Image(systemName: systemImage)
                    .accessibilityHidden(true)
            }
            Text(text.uppercased())
                .tracking(Theme.eyebrowTracking)
        }
        .font(TypeScale.eyebrow)
        .foregroundStyle(color)
    }
}

struct SectionHeader: View {
    var title: String
    var subtitle: String? = nil

    var body: some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(title)
                .font(TypeScale.section)
                .foregroundStyle(Theme.ink)
                .accessibilityAddTraits(.isHeader)
            if let subtitle {
                Text(subtitle)
                    .font(TypeScale.caption)
                    .foregroundStyle(Theme.inkSecondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

/// Rounded square with an SF Symbol, used at the start of rows and link cards.
struct IconTile: View {
    var systemImage: String
    var tint: Color = Theme.accent
    var size: CGFloat = 36

    var body: some View {
        Image(systemName: systemImage)
            .font(.system(size: size * 0.44, weight: .semibold))
            .foregroundStyle(tint)
            .frame(width: size, height: size)
            .background {
                RoundedRectangle(cornerRadius: size * 0.3, style: .continuous)
                    .fill(tint.opacity(0.13))
            }
            .accessibilityHidden(true)
    }
}

// MARK: - Pills

/// Colored dot + status label, e.g. "Outside".
struct StatusPill: View {
    var status: BaselineStatus
    var text: String? = nil
    /// Use fixed colors when the pill sits on the dark signature card.
    var onSignature = false

    private var tint: Color {
        onSignature ? Theme.statusOnSignature(status) : Theme.status(status)
    }

    var body: some View {
        HStack(spacing: 6) {
            Circle()
                .fill(tint)
                .frame(width: 7, height: 7)
                .accessibilityHidden(true)
            Text(text ?? status.label)
        }
        .font(.caption.weight(.semibold))
        .foregroundStyle(tint)
        .padding(.horizontal, 10)
        .padding(.vertical, 5)
        .background(Capsule().fill(tint.opacity(0.15)))
        .accessibilityElement(children: .combine)
    }
}

/// General-purpose capsule label.
struct Pill: View {
    var text: String
    var systemImage: String? = nil
    var tint: Color = Theme.accent

    var body: some View {
        HStack(spacing: 5) {
            if let systemImage {
                Image(systemName: systemImage)
                    .accessibilityHidden(true)
            }
            Text(text)
        }
        .font(.caption.weight(.semibold))
        .foregroundStyle(tint)
        .padding(.horizontal, 10)
        .padding(.vertical, 5)
        .background(Capsule().fill(tint.opacity(0.13)))
        .accessibilityElement(children: .combine)
    }
}

/// Tappable-looking capsule used for quick tags in the Journal.
struct ChipLabel: View {
    var title: String
    var systemImage: String

    var body: some View {
        HStack(spacing: 6) {
            Image(systemName: systemImage)
                .accessibilityHidden(true)
            Text(title)
                .lineLimit(1)
                .minimumScaleFactor(0.8)
        }
        .font(.subheadline.weight(.medium))
        .foregroundStyle(Theme.accent)
        .padding(.horizontal, 12)
        .padding(.vertical, 9)
        .frame(maxWidth: .infinity)
        .background(Capsule().fill(Theme.accentSoft))
        .overlay(Capsule().strokeBorder(Theme.accent.opacity(0.18)))
        .contentShape(Capsule())
    }
}

// MARK: - Score ring

/// The app's namesake: a 0–100 ring with the number in the middle.
struct ScoreRing: View {
    var score: Int?
    var tint: Color
    var track: Color = Theme.surfaceSunken
    var lineWidth: CGFloat = 8
    var numberFont: Font = TypeScale.metric
    var numberColor: Color = Theme.ink
    var caption: String? = nil
    var captionColor: Color = Theme.inkSecondary

    private var progress: Double {
        Double(min(max(score ?? 0, 0), 100)) / 100
    }

    var body: some View {
        ZStack {
            Circle()
                .stroke(track, lineWidth: lineWidth)
            Circle()
                .trim(from: 0, to: progress)
                .stroke(tint, style: StrokeStyle(lineWidth: lineWidth, lineCap: .round))
                .rotationEffect(.degrees(-90))
                .animation(.easeOut(duration: 0.6), value: progress)
            VStack(spacing: 0) {
                Text(score.map { String($0) } ?? "—")
                    .font(numberFont)
                    .foregroundStyle(score == nil ? Theme.inkTertiary : numberColor)
                if let caption {
                    Text(caption)
                        .font(TypeScale.micro)
                        .foregroundStyle(captionColor)
                }
            }
            .lineLimit(1)
            .minimumScaleFactor(0.5)
            .padding(lineWidth * 1.2)
        }
        .padding(lineWidth / 2)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(caption ?? "Score")
        .accessibilityValue(score.map { String($0) + " out of 100" } ?? "Not enough data")
    }
}

/// Card with a ring, a title and one line of context. Used for Readiness, Sleep and Activity.
struct ScoreTile: View {
    var title: String
    var systemImage: String
    var score: Int?
    var caption: String
    /// Defaults to the score band color. Pass a fixed tint for loads where higher isn't better.
    var tint: Color? = nil

    var body: some View {
        VStack(spacing: Space.s) {
            ScoreRing(score: score, tint: tint ?? Theme.scoreTint(score), lineWidth: 7)
                .frame(width: 74, height: 74)
            VStack(spacing: 3) {
                HStack(spacing: 5) {
                    Image(systemName: systemImage)
                        .foregroundStyle(Theme.accent)
                        .accessibilityHidden(true)
                    Text(title)
                        .foregroundStyle(Theme.ink)
                }
                .font(.subheadline.weight(.semibold))
                .lineLimit(1)
                .minimumScaleFactor(0.8)
                Text(caption)
                    .font(TypeScale.micro)
                    .foregroundStyle(Theme.inkSecondary)
                    .multilineTextAlignment(.center)
                    .lineLimit(2)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
        .cardStyle(padding: Space.s, radius: Radius.tile)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(title)
        .accessibilityValue(accessibilityText)
        .accessibilityAddTraits(.isButton)
    }

    private var accessibilityText: String {
        let value = score.map { String($0) + " out of 100" } ?? "Not enough data"
        return value + ". " + caption
    }
}

// MARK: - Signal badge (signature card)

/// One signal on the Body Brief card: name, latest value, usual value, status dot.
struct SignalBadge: View {
    var reading: MetricSnapshot

    private var tint: Color { Theme.statusOnSignature(reading.status) }

    private var valueText: String {
        reading.observed.map { reading.metric.display($0) } ?? "—"
    }

    private var usualText: String {
        if let mean = reading.mean {
            return "usual \(reading.metric.display(mean))"
        }
        let needed = BaselineParameters.defaultMinimumSampleCount
        return "\(min(reading.sampleCount, needed)) of \(needed) days"
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 3) {
            HStack(spacing: 5) {
                Circle()
                    .fill(tint)
                    .frame(width: 6, height: 6)
                Text(reading.metric.displayName.uppercased())
                    .tracking(1.1)
            }
            .font(.caption2.weight(.semibold).monospaced())
            .foregroundStyle(Theme.mint)
            Text(valueText)
                .font(TypeScale.metric)
                .foregroundStyle(Color.white)
            Text(usualText)
                .font(TypeScale.micro)
                .foregroundStyle(Theme.mintSoft)
        }
        .lineLimit(1)
        .minimumScaleFactor(0.7)
        .padding(.horizontal, 10)
        .padding(.vertical, 8)
        .frame(maxWidth: .infinity, minHeight: 66, alignment: .leading)
        .background {
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .fill(Color.white.opacity(0.06))
        }
        .overlay {
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .strokeBorder(tint.opacity(reading.status == .clear || reading.status == .learning ? 0.28 : 0.6))
                .allowsHitTesting(false)
        }
        .contentShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(reading.metric.longName)
        .accessibilityValue("\(valueText), \(usualText), \(reading.status.label)")
    }
}

// MARK: - Notices and links

struct NoticeBanner: View {
    enum Tone {
        case neutral, info, caution, critical

        var tint: Color {
            switch self {
            case .neutral: Theme.accent
            case .info: Theme.status(.info)
            case .caution: Theme.status(.warn)
            case .critical: Theme.status(.high)
            }
        }
    }

    var title: String
    var detail: String? = nil
    var systemImage: String
    var tone: Tone = .neutral

    var body: some View {
        HStack(alignment: .top, spacing: Space.s) {
            IconTile(systemImage: systemImage, tint: tone.tint, size: 30)
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(Theme.ink)
                if let detail {
                    Text(detail)
                        .font(TypeScale.caption)
                        .foregroundStyle(Theme.inkSecondary)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
            Spacer(minLength: 0)
        }
        .cardStyle(padding: Space.s, radius: Radius.tile)
        .accessibilityElement(children: .combine)
    }
}

/// Full-width card that leads somewhere else.
struct LinkCard: View {
    var title: String
    var detail: String
    var systemImage: String
    var badge: String? = nil

    var body: some View {
        HStack(spacing: Space.s) {
            IconTile(systemImage: systemImage)
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(TypeScale.headline)
                    .foregroundStyle(Theme.ink)
                Text(detail)
                    .font(TypeScale.caption)
                    .foregroundStyle(Theme.inkSecondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
            Spacer(minLength: 0)
            if let badge {
                Pill(text: badge, tint: Theme.status(.warn))
            }
            Image(systemName: "chevron.right")
                .font(.caption.weight(.semibold))
                .foregroundStyle(Theme.inkTertiary)
                .accessibilityHidden(true)
        }
        .cardStyle()
        .accessibilityElement(children: .combine)
    }
}

// MARK: - Explanations

/// One part of a score: name, signed points, a centered bar and the plain-language reason.
struct ContributionRow: View {
    var contribution: ScoreContribution
    /// Largest absolute points in the group, so bars share one scale.
    var scale: Double

    private var tint: Color {
        guard contribution.included else { return Theme.inkTertiary }
        return contribution.points >= 0 ? Theme.status(.clear) : Theme.status(.warn)
    }

    private var pointsText: String {
        guard contribution.included else { return "Left out" }
        return String(format: "%+.1f", contribution.points)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 7) {
            HStack(alignment: .firstTextBaseline) {
                Text(contribution.name)
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(Theme.ink)
                Spacer()
                Text(pointsText)
                    .font(TypeScale.metricSmall)
                    .foregroundStyle(tint)
            }
            DivergingBar(value: contribution.included ? contribution.points : 0, scale: scale, tint: tint)
                .frame(height: 8)
            Text(contribution.detail)
                .font(TypeScale.caption)
                .foregroundStyle(Theme.inkSecondary)
                .fixedSize(horizontal: false, vertical: true)
        }
        .accessibilityElement(children: .combine)
    }

    static func scale(for parts: [ScoreContribution]) -> Double {
        max(parts.map { abs($0.points) }.max() ?? 0, 5)
    }
}

/// Bar that grows left (negative) or right (positive) from a center line.
struct DivergingBar: View {
    var value: Double
    var scale: Double
    var tint: Color

    var body: some View {
        GeometryReader { proxy in
            let half = proxy.size.width / 2
            let fraction = scale > 0 ? min(abs(value) / scale, 1) : 0
            let width = value == 0 ? 0 : max(half * fraction, 4)
            ZStack(alignment: .leading) {
                Capsule()
                    .fill(Theme.surfaceSunken)
                Capsule()
                    .fill(tint)
                    .frame(width: width)
                    .offset(x: value >= 0 ? half : half - width)
                Rectangle()
                    .fill(Theme.inkTertiary)
                    .frame(width: 1.5)
                    .offset(x: half - 0.75)
            }
        }
        .accessibilityHidden(true)
    }
}

/// Bar for a ratio where 1.0 is "your usual day". Fills to 2.0.
struct RatioBar: View {
    var title: String
    var systemImage: String
    var ratio: Double?

    private var clamped: Double { min(max(ratio ?? 0, 0), 2) }

    var body: some View {
        VStack(alignment: .leading, spacing: 7) {
            HStack {
                Label(title, systemImage: systemImage)
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(Theme.ink)
                Spacer()
                Text(ratio.map { String(format: "%.2f×", $0) } ?? "No data")
                    .font(TypeScale.metricSmall)
                    .foregroundStyle(ratio == nil ? Theme.inkTertiary : Theme.ink)
            }
            GeometryReader { proxy in
                let width = proxy.size.width
                ZStack(alignment: .leading) {
                    Capsule()
                        .fill(Theme.surfaceSunken)
                    Capsule()
                        .fill(Theme.accent)
                        .frame(width: width * clamped / 2)
                    Rectangle()
                        .fill(Theme.ink.opacity(0.55))
                        .frame(width: 2, height: 14)
                        .offset(x: width / 2 - 1)
                }
            }
            .frame(height: 8)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(title)
        .accessibilityValue(ratio.map { String(format: "%.2f times your usual day", $0) } ?? "No data")
    }
}

// MARK: - Stats

struct StatItem: Identifiable {
    var label: String
    var value: String
    var id: String { label }
}

/// Two-column grid of labelled numbers.
struct StatGrid: View {
    var items: [StatItem]

    var body: some View {
        LazyVGrid(
            columns: [GridItem(.flexible(), spacing: Space.s), GridItem(.flexible(), spacing: Space.s)],
            spacing: Space.s
        ) {
            ForEach(items) { item in
                VStack(alignment: .leading, spacing: 4) {
                    Text(item.label.uppercased())
                        .font(.caption2.weight(.semibold).monospaced())
                        .tracking(1)
                        .foregroundStyle(Theme.inkSecondary)
                        .lineLimit(1)
                        .minimumScaleFactor(0.8)
                    Text(item.value)
                        .font(TypeScale.metric)
                        .foregroundStyle(Theme.ink)
                        .lineLimit(1)
                        .minimumScaleFactor(0.7)
                }
                .padding(Space.s)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background {
                    RoundedRectangle(cornerRadius: Radius.control, style: .continuous)
                        .fill(Theme.surfaceSunken)
                }
                .accessibilityElement(children: .combine)
            }
        }
    }
}

/// The standing disclaimer, set the same way on every screen.
struct DisclaimerFooter: View {
    var lines: [String]

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            ForEach(lines, id: \.self) { line in
                Text(line)
            }
        }
        .font(TypeScale.caption)
        .foregroundStyle(Theme.inkTertiary)
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.top, Space.xs)
    }
}

// MARK: - Formatting

extension MetricKind {
    /// Value with unit, with thousands separators for steps.
    func display(_ value: Double) -> String {
        switch self {
        case .steps:
            return Int(value.rounded()).formatted()
        case .hrv, .rhr, .sleep:
            return formatWithUnit(value)
        }
    }
}

#if DEBUG
#Preview("Components") {
    ScrollView {
        VStack(spacing: Space.m) {
            HStack(spacing: Space.s) {
                ScoreTile(title: "Readiness", systemImage: "bolt.heart", score: 63, caption: "Medium confidence")
                ScoreTile(title: "Sleep", systemImage: "moon.stars", score: 86, caption: "Includes stages")
                ScoreTile(title: "Activity", systemImage: "flame", score: nil, caption: "Not enough data")
            }
            HStack {
                ForEach(BaselineStatus.allCases, id: \.self) { StatusPill(status: $0) }
            }
            NoticeBanner(title: "Sample data", detail: "This is an example, not your health data.", systemImage: "flask", tone: .info)
            LinkCard(title: "Journal", detail: "Tag a day and see what tends to change afterward.", systemImage: "book.closed")
        }
        .padding()
    }
    .screenBackground()
}
#endif
