import SwiftUI
import BaselineCore

/// Every design token and component, in each of its states, on one scrolling page.
/// Uses hand-built sample snapshots only. Reach it from Settings > Component gallery (debug builds)
/// or launch the simulator with `--open-screen gallery`.
struct ComponentGalleryView: View {
    @State private var scenario: SampleScenario = .offBaseline

    private var sample: BaselineSnapshot { .sample(scenario) }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Space.xxl) {
                intro
                colors
                typography
                rings
                tiles
                pills
                signature
                banners
                explanations
                stats
                chips
                emptyStates
            }
            .padding(.horizontal, Space.l)
            .padding(.vertical, Space.m)
            .frame(maxWidth: 600)
            .frame(maxWidth: .infinity)
        }
        .screenBackground()
        .navigationTitle("Components")
        .navigationBarTitleDisplayMode(.inline)
    }

    // MARK: Sections

    private var intro: some View {
        VStack(alignment: .leading, spacing: 6) {
            Eyebrow("Baseline Ring design system")
            Text("Components")
                .font(TypeScale.display)
                .foregroundStyle(Theme.ink)
            Text("Every building block of the app, shown with sample data. Switch your device to dark mode to see the other palette.")
                .font(TypeScale.body)
                .foregroundStyle(Theme.inkSecondary)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    private var colors: some View {
        GallerySection(title: "Color", note: "Surfaces and ink adapt to light and dark. Forest and mint stay fixed.") {
            swatchGrid([
                Swatch(name: "Canvas", color: Theme.canvas),
                Swatch(name: "Surface", color: Theme.surface),
                Swatch(name: "Sunken", color: Theme.surfaceSunken),
                Swatch(name: "Ink", color: Theme.ink),
                Swatch(name: "Ink 2", color: Theme.inkSecondary),
                Swatch(name: "Ink 3", color: Theme.inkTertiary),
                Swatch(name: "Accent", color: Theme.accent),
                Swatch(name: "Forest", color: Theme.forest),
                Swatch(name: "Mint", color: Theme.mint)
            ])
            swatchGrid(BaselineStatus.allCases.map { Swatch(name: $0.label, color: Theme.status($0)) })
        }
    }

    private var typography: some View {
        GallerySection(title: "Type", note: "Serif for headings, rounded for numbers, mono for labels.") {
            VStack(alignment: .leading, spacing: Space.s) {
                Text("Display · Your body, today.").font(TypeScale.display)
                Text("Title · Close to your usual.").font(TypeScale.title)
                Text("Section · What moved it").font(TypeScale.section)
                Text("Headline · Journal").font(TypeScale.headline)
                Text("Body · Every signal is inside your range.").font(TypeScale.body)
                Text("Metric · 63  41 ms  7.4 h").font(TypeScale.metricLarge)
                Eyebrow("Eyebrow · body brief")
            }
            .foregroundStyle(Theme.ink)
            .cardStyle()
        }
    }

    private var rings: some View {
        GallerySection(title: "Score ring", note: "Green at 70 and up, amber 50–69, red under 50, dash when withheld.") {
            HStack(spacing: Space.m) {
                ForEach([92, 63, 41], id: \.self) { value in
                    ScoreRing(score: value, tint: Theme.scoreTint(value), caption: "of 100")
                        .frame(width: 76, height: 76)
                }
                ScoreRing(score: nil, tint: Theme.scoreTint(nil))
                    .frame(width: 76, height: 76)
            }
            .frame(maxWidth: .infinity)
            .cardStyle()
        }
    }

    private var tiles: some View {
        GallerySection(title: "Score tile", note: "Today shows each score once, as one of these.") {
            HStack(alignment: .top, spacing: Space.s) {
                ScoreTile(title: "Readiness", systemImage: "bolt.heart", score: 63, caption: "Medium confidence")
                ScoreTile(title: "Sleep", systemImage: "moon.stars", score: 86, caption: "With sleep stages")
                ScoreTile(title: "Activity", systemImage: "flame", score: nil, caption: "Not enough data", tint: Theme.status(.info))
            }
            .fixedSize(horizontal: false, vertical: true)
        }
    }

    private var pills: some View {
        GallerySection(title: "Pills", note: "Status pills for each baseline state, plus a neutral pill.") {
            VStack(alignment: .leading, spacing: Space.s) {
                HStack(spacing: Space.xs) {
                    ForEach(Array(BaselineStatus.allCases.prefix(3)), id: \.self) { StatusPill(status: $0) }
                }
                HStack(spacing: Space.xs) {
                    ForEach(Array(BaselineStatus.allCases.suffix(2)), id: \.self) { StatusPill(status: $0) }
                    Pill(text: "Medium confidence")
                }
            }
            .cardStyle()
        }
    }

    private var signature: some View {
        GallerySection(title: "Body Brief", note: "The signature card. Each badge opens its own signal.") {
            Picker("State", selection: $scenario) {
                ForEach(SampleScenario.allCases) { Text($0.title).tag($0) }
            }
            .pickerStyle(.menu)
            BodyBriefCard(snapshot: sample, linksEnabled: false)
            HStack(spacing: Space.xs) {
                ForEach(sample.metrics) { SignalBadge(reading: $0) }
            }
            .padding(Space.s)
            .background {
                RoundedRectangle(cornerRadius: Radius.tile, style: .continuous)
                    .fill(Theme.signatureGradient)
            }
        }
    }

    private var banners: some View {
        GallerySection(title: "Notices and links", note: "One banner per tone, and the link card.") {
            NoticeBanner(title: "Sample data", detail: "This is an example, not your health data.", systemImage: "flask", tone: .info)
            NoticeBanner(title: "These readings are from Dec 28", detail: "Pull down to read the latest from Apple Health.", systemImage: "clock.arrow.circlepath", tone: .caution)
            NoticeBanner(title: "Couldn’t refresh", detail: "Health access was turned off.", systemImage: "exclamationmark.triangle", tone: .critical)
            LinkCard(title: "Journal", detail: "Tag a day and see what tends to change afterward.", systemImage: "book.closed")
            LinkCard(title: "Alerts", detail: "Pattern breaks you haven’t acknowledged.", systemImage: "bell", badge: "2 open")
        }
    }

    private var explanations: some View {
        GallerySection(title: "Explanations", note: "How a score was built, and how a day compares with usual.") {
            ContributionList(parts: BaselineSnapshot.sample(.offBaseline).readiness?.contributions ?? [])
            ContributionList(parts: BaselineSnapshot.sample(.learning).readiness?.contributions.prefix(2).map { $0 } ?? [])
            VStack(alignment: .leading, spacing: Space.m) {
                RatioBar(title: "Steps", systemImage: "figure.walk", ratio: 0.93)
                RatioBar(title: "Active energy", systemImage: "flame", ratio: 1.42)
                RatioBar(title: "Workout minutes", systemImage: "heart.circle", ratio: nil)
            }
            .cardStyle()
        }
    }

    private var stats: some View {
        GallerySection(title: "Stats and trend", note: "Numbers behind a signal, and its recent days.") {
            StatGrid(items: [
                StatItem(label: "Baseline", value: "55 ms"),
                StatItem(label: "Spread (σ)", value: "4 ms"),
                StatItem(label: "z-score", value: "-3.50"),
                StatItem(label: "Days in window", value: "21")
            ])
            MetricTrendChart(points: Self.trend, mean: 55, stddev: 4, tint: Theme.status(.high), label: "HRV")
                .frame(height: 180)
                .cardStyle()
        }
    }

    private var chips: some View {
        GallerySection(title: "Tag chips", note: "Quick tags in the Journal.") {
            LazyVGrid(columns: [GridItem(.adaptive(minimum: 104), spacing: Space.xs)], spacing: Space.xs) {
                ForEach(DayTagKind.allCases) { kind in
                    ChipLabel(title: kind == .custom ? "Add custom" : kind.displayName, systemImage: kind.symbol)
                }
            }
            .cardStyle()
        }
    }

    private var emptyStates: some View {
        GallerySection(title: "Empty state", note: "Shown when a screen has nothing to show yet.") {
            ContentUnavailableView(
                "No pattern breaks",
                systemImage: "checkmark.seal",
                description: Text("When a signal leaves your usual range, it shows up here.")
            )
            .cardStyle()
        }
    }

    // MARK: Helpers

    private func swatchGrid(_ swatches: [Swatch]) -> some View {
        LazyVGrid(columns: [GridItem(.adaptive(minimum: 96), spacing: Space.s)], spacing: Space.s) {
            ForEach(swatches) { swatch in
                VStack(alignment: .leading, spacing: 6) {
                    RoundedRectangle(cornerRadius: Radius.control, style: .continuous)
                        .fill(swatch.color)
                        .frame(height: 52)
                        .overlay {
                            RoundedRectangle(cornerRadius: Radius.control, style: .continuous)
                                .strokeBorder(Theme.hairline)
                        }
                    Text(swatch.name)
                        .font(TypeScale.caption)
                        .foregroundStyle(Theme.inkSecondary)
                }
            }
        }
    }

    private static let trend: [TrendPoint] = {
        let today = Calendar.current.startOfDay(for: .now)
        let values: [Double] = [54, 57, 52, 56, 59, 55, 53, 58, 56, 54, 51, 55, 57, 60, 56, 53, 55, 58, 54, 49, 41]
        return values.enumerated().compactMap { offset, value in
            let daysAgo = values.count - 1 - offset
            guard let day = Calendar.current.date(byAdding: .day, value: -daysAgo, to: today) else { return nil }
            return TrendPoint(day: day, value: value)
        }
    }()
}

private struct Swatch: Identifiable {
    var name: String
    var color: Color
    var id: String { name }
}

/// Titled block in the gallery.
private struct GallerySection<Content: View>: View {
    var title: String
    var note: String
    @ViewBuilder var content: Content

    var body: some View {
        VStack(alignment: .leading, spacing: Space.s) {
            SectionHeader(title: title, subtitle: note)
            content
        }
    }
}

#if DEBUG
#Preview("Component gallery") {
    ComponentGalleryView().previewHost(.offBaseline)
}
#endif
