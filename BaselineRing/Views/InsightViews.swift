import SwiftUI
import SwiftData
import BaselineCore

// MARK: - Shared score layout

/// Big ring plus a one-line read and context pills. Top of every score screen.
struct ScoreHeader: View {
    var eyebrow: String
    var score: Int?
    var tint: Color
    var headline: String
    var pills: [String]

    var body: some View {
        HStack(alignment: .center, spacing: Space.l) {
            ScoreRing(
                score: score,
                tint: tint,
                lineWidth: 11,
                numberFont: TypeScale.metricLarge,
                caption: score == nil ? nil : "of 100"
            )
            .frame(width: 116, height: 116)
            VStack(alignment: .leading, spacing: Space.xs) {
                Eyebrow(eyebrow)
                Text(headline)
                    .font(TypeScale.section)
                    .foregroundStyle(Theme.ink)
                    .fixedSize(horizontal: false, vertical: true)
                    .accessibilityAddTraits(.isHeader)
                VStack(alignment: .leading, spacing: 6) {
                    ForEach(pills, id: \.self) { Pill(text: $0) }
                }
            }
            Spacer(minLength: 0)
        }
        .cardStyle(padding: Space.l)
    }

    /// Plain read of a 0–100 score where 80 is a neutral day.
    static func read(_ score: Int?) -> String {
        switch Theme.scoreBand(score) {
        case .clear: "Near your usual."
        case .warn, .info: "Below your usual."
        case .high: "Well below your usual."
        case .learning: "Not enough data yet."
        }
    }
}

/// Card listing each part of a score with a shared-scale bar.
struct ContributionList: View {
    var parts: [ScoreContribution]

    var body: some View {
        let scale = ContributionRow.scale(for: parts)
        VStack(alignment: .leading, spacing: Space.m) {
            ForEach(Array(parts.enumerated()), id: \.element.id) { index, part in
                if index != 0 {
                    Divider().overlay(Theme.hairline)
                }
                ContributionRow(contribution: part, scale: scale)
            }
        }
        .cardStyle()
    }
}

// MARK: - Readiness

struct ReadinessDetailView: View {
    @Environment(AppModel.self) private var model

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Space.xl) {
                if let readiness = model.snapshot.readiness {
                    ScoreHeader(
                        eyebrow: "Readiness",
                        score: readiness.score,
                        tint: Theme.scoreTint(readiness.score),
                        headline: ScoreHeader.read(readiness.score),
                        pills: ["\(readiness.confidence.label) confidence"]
                    )
                    VStack(alignment: .leading, spacing: Space.s) {
                        SectionHeader(title: "What moved it", subtitle: "Points added to or taken from a neutral day of 80.")
                        ContributionList(parts: readiness.contributions)
                    }
                    if let load = model.snapshot.activityLoad {
                        NavigationLink {
                            ActivityDetailView()
                        } label: {
                            LinkCard(
                                title: "Activity load \(Int(load.value.rounded()))",
                                detail: "Your latest full day, which feeds tomorrow’s readiness.",
                                systemImage: "flame"
                            )
                        }
                        .buttonStyle(.plain)
                    }
                    if let pattern = model.snapshot.patternChange, pattern.isActive {
                        NoticeBanner(
                            title: pattern.headline,
                            detail: pattern.explanation,
                            systemImage: "waveform.path.ecg",
                            tone: .caution
                        )
                    }
                } else {
                    ContentUnavailableView(
                        "No readiness yet",
                        systemImage: "bolt.heart",
                        description: Text("Refresh after allowing Health access to build a readiness score.")
                    )
                }
                DisclaimerFooter(lines: [AlertCopy.footer])
            }
            .padding(.horizontal, Space.l)
            .padding(.vertical, Space.m)
            .frame(maxWidth: 600)
            .frame(maxWidth: .infinity)
        }
        .screenBackground()
        .navigationTitle("Readiness")
        .navigationBarTitleDisplayMode(.inline)
    }
}

// MARK: - Sleep

struct SleepDetailView: View {
    @Environment(AppModel.self) private var model

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Space.xl) {
                if let sleep = model.snapshot.sleepScore {
                    ScoreHeader(
                        eyebrow: "Sleep",
                        score: sleep.score,
                        tint: Theme.scoreTint(sleep.score),
                        headline: ScoreHeader.read(sleep.score),
                        pills: [
                            "\(sleep.confidence.label) confidence",
                            sleep.usedStages ? "Uses sleep stages" : "Duration only"
                        ]
                    )
                    VStack(alignment: .leading, spacing: Space.s) {
                        SectionHeader(title: "What moved it", subtitle: "Each part compared with your own recent nights.")
                        ContributionList(parts: sleep.contributions)
                    }
                } else {
                    ContentUnavailableView(
                        "No sleep score yet",
                        systemImage: "moon.stars",
                        description: Text("A sleep score appears after a refresh with enough nights.")
                    )
                }
                DisclaimerFooter(lines: [AlertCopy.footer])
            }
            .padding(.horizontal, Space.l)
            .padding(.vertical, Space.m)
            .frame(maxWidth: 600)
            .frame(maxWidth: .infinity)
        }
        .screenBackground()
        .navigationTitle("Sleep")
        .navigationBarTitleDisplayMode(.inline)
    }
}

// MARK: - Activity

struct ActivityDetailView: View {
    @Environment(AppModel.self) private var model

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Space.xl) {
                if let load = model.snapshot.activityLoad {
                    ScoreHeader(
                        eyebrow: "Activity load",
                        score: Int(load.value.rounded()),
                        tint: Theme.status(.info),
                        headline: "Your latest full day.",
                        pills: ["About 67 is a typical day"]
                    )
                    VStack(alignment: .leading, spacing: Space.s) {
                        SectionHeader(title: "What went into it", subtitle: "Each input against your usual day. The line marks 1×.")
                        VStack(alignment: .leading, spacing: Space.m) {
                            RatioBar(title: "Steps", systemImage: "figure.walk", ratio: load.stepsComponent)
                            RatioBar(title: "Active energy", systemImage: "flame", ratio: load.energyComponent)
                            RatioBar(title: "Workout minutes", systemImage: "heart.circle", ratio: load.zoneComponent)
                        }
                        .cardStyle()
                    }
                    Text(load.explanation)
                        .font(TypeScale.body)
                        .foregroundStyle(Theme.inkSecondary)
                        .fixedSize(horizontal: false, vertical: true)
                        .cardStyle()
                } else {
                    ContentUnavailableView(
                        "No activity load yet",
                        systemImage: "flame",
                        description: Text("Activity load appears once a full day of steps or workouts is in Apple Health.")
                    )
                }
                DisclaimerFooter(lines: [AlertCopy.footer])
            }
            .padding(.horizontal, Space.l)
            .padding(.vertical, Space.m)
            .frame(maxWidth: 600)
            .frame(maxWidth: .infinity)
        }
        .screenBackground()
        .navigationTitle("Activity")
        .navigationBarTitleDisplayMode(.inline)
    }
}

// MARK: - Journal

struct JournalView: View {
    @Environment(AppModel.self) private var model
    @Environment(\.modelContext) private var context
    @Query(sort: \DayTag.createdAt, order: .reverse) private var tags: [DayTag]
    @Query(sort: \DailyMetric.day) private var daily: [DailyMetric]
    @State private var day = Date()
    @State private var custom = ""

    private var customLabel: String {
        custom.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    var body: some View {
        List {
            Section {
                DatePicker("Day", selection: $day, displayedComponents: .date)
                TextField("Custom label", text: $custom)
                LazyVGrid(columns: [GridItem(.adaptive(minimum: 104), spacing: Space.xs)], spacing: Space.xs) {
                    ForEach(DayTagKind.allCases) { kind in
                        Button {
                            add(kind)
                        } label: {
                            ChipLabel(title: kind == .custom ? "Add custom" : kind.displayName, systemImage: kind.symbol)
                        }
                        .buttonStyle(.plain)
                        .disabled(kind == .custom && customLabel.isEmpty)
                        .opacity(kind == .custom && customLabel.isEmpty ? 0.45 : 1)
                    }
                }
                .padding(.vertical, Space.xxs)
            } header: {
                Text("Add a tag")
            } footer: {
                Text("Tags are notes you add. They are not a reading from the watch.")
            }
            .listRowBackground(Theme.surface)

            Section("Recent tags") {
                if tags.isEmpty {
                    Text("No tags yet.")
                        .foregroundStyle(Theme.inkSecondary)
                } else {
                    ForEach(tags) { tag in
                        HStack(spacing: Space.s) {
                            IconTile(systemImage: tag.kind.symbol, size: 30)
                            VStack(alignment: .leading, spacing: 2) {
                                Text(tag.record().label)
                                    .foregroundStyle(Theme.ink)
                                Text(tag.day.formatted(date: .abbreviated, time: .omitted))
                                    .font(TypeScale.caption)
                                    .foregroundStyle(Theme.inkSecondary)
                            }
                        }
                    }
                    .onDelete(perform: delete)
                }
            }
            .listRowBackground(Theme.surface)

            Section("Average next-day difference") {
                if impacts.isEmpty {
                    Text("Tag a few days. Effects show after \(TagEffectCalculator.minimumSamples) tagged nights with a following day of data.")
                        .font(TypeScale.body)
                        .foregroundStyle(Theme.inkSecondary)
                } else {
                    ForEach(impacts) { impact in
                        VStack(alignment: .leading, spacing: 6) {
                            HStack {
                                Text(impact.label)
                                    .font(TypeScale.headline)
                                    .foregroundStyle(Theme.ink)
                                Spacer()
                                if let delta = impact.readinessDelta {
                                    Pill(
                                        text: String(format: "%+.0f readiness", delta),
                                        tint: delta >= 0 ? Theme.status(.clear) : Theme.status(.warn)
                                    )
                                }
                            }
                            Text(impact.explanation)
                                .font(TypeScale.body)
                                .foregroundStyle(Theme.inkSecondary)
                        }
                        .padding(.vertical, Space.xxs)
                    }
                }
            }
            .listRowBackground(Theme.surface)

            Section {
                Text(AlertCopy.footer)
                    .font(TypeScale.caption)
                    .foregroundStyle(Theme.inkTertiary)
            }
            .listRowBackground(Color.clear)
        }
        .themedList()
        .navigationTitle("Journal")
    }

    private var impacts: [TagImpact] {
        let aggregates = daily.map {
            DailyAggregate(metric: $0.metricKind, day: $0.day, value: $0.value, sampleCount: $0.sampleCount)
        }
        return TagEffectCalculator.impacts(
            tags: tags.map { $0.record() },
            daily: aggregates,
            activityDays: model.enrichment.activityDays,
            calendar: .current
        )
    }

    private func add(_ kind: DayTagKind) {
        let label = customLabel
        if kind == .custom, label.isEmpty { return }
        let start = Calendar.current.startOfDay(for: day)
        context.insert(DayTag(day: start, kind: kind, customLabel: kind == .custom ? label : nil))
        try? context.save()
        if kind == .custom { custom = "" }
    }

    private func delete(at offsets: IndexSet) {
        for index in offsets {
            context.delete(tags[index])
        }
        try? context.save()
    }
}

#if DEBUG
#Preview("Readiness") { ReadinessDetailView().previewHost(.offBaseline) }
#Preview("Readiness · learning") { ReadinessDetailView().previewHost(.learning) }
#Preview("Sleep") { SleepDetailView().previewHost(.clear) }
#Preview("Activity") { ActivityDetailView().previewHost(.offBaseline) }
#Preview("Journal") { JournalView().previewHost(.offBaseline) }
#endif
