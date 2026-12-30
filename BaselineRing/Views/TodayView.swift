import SwiftData
import SwiftUI
import BaselineCore

struct TodayView: View {
    @Environment(AppModel.self) private var model
    @Environment(\.modelContext) private var context
    @Environment(\.dynamicTypeSize) private var typeSize
    @Query(sort: \AnomalyAlert.createdAt, order: .reverse) private var alerts: [AnomalyAlert]

    private var snapshot: BaselineSnapshot { model.snapshot }

    private var openAlertCount: Int {
        alerts.filter { !$0.acknowledged }.count
    }

    private var alertsLabel: String {
        openAlertCount > 0 ? "Alerts, \(openAlertCount) open" : "Alerts"
    }

    private var needsHealthAccess: Bool {
        !snapshot.isExample && (!snapshot.hasBeenWritten || !model.didRequestHealthAccess)
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Space.xl) {
                masthead
                notices
                if needsHealthAccess {
                    connectPanel
                }
                BodyBriefCard(snapshot: snapshot, isRefreshing: model.isRefreshing)
                scores
                NavigationLink {
                    JournalView()
                } label: {
                    LinkCard(
                        title: "Journal",
                        detail: "Tag a day and see what tends to change afterward.",
                        systemImage: "book.closed"
                    )
                }
                .buttonStyle(.plain)
                DisclaimerFooter(lines: footerLines)
            }
            .frame(maxWidth: 600)
            .padding(.horizontal, Space.l)
            .padding(.bottom, Space.xxl)
            .frame(maxWidth: .infinity)
        }
        .screenBackground()
        .navigationTitle("Today")
        .navigationBarTitleDisplayMode(.inline)
        .refreshable { await model.refresh(context: context, source: .health) }
        .toolbar {
            ToolbarItem(placement: .topBarLeading) {
                NavigationLink {
                    AlertsView()
                } label: {
                    Image(systemName: openAlertCount > 0 ? "bell.badge" : "bell")
                        .accessibilityLabel(alertsLabel)
                }
            }
            ToolbarItem(placement: .topBarTrailing) {
                NavigationLink {
                    SettingsView()
                } label: {
                    Image(systemName: "gearshape")
                        .accessibilityLabel("Settings")
                }
            }
        }
        .tint(Theme.accent)
    }

    // MARK: Masthead

    /// Dated from the snapshot, not from the clock, so old data never reads as "today".
    private var masthead: some View {
        VStack(alignment: .leading, spacing: 6) {
            Eyebrow(mastheadEyebrow)
            Text(snapshot.isStale ? "Your latest read." : "Your body, today.")
                .font(TypeScale.display)
                .foregroundStyle(Theme.ink)
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityAddTraits(.isHeader)
        }
        .padding(.top, Space.xs)
    }

    private var mastheadEyebrow: String {
        let date = snapshot.hasBeenWritten ? snapshot.updatedAt : Date.now
        let day = date.formatted(.dateTime.weekday(.wide).month(.abbreviated).day())
        return snapshot.isStale ? "As of \(day)" : day
    }

    @ViewBuilder
    private var notices: some View {
        if snapshot.isStale || model.lastError != nil {
            VStack(spacing: Space.s) {
                if snapshot.isStale {
                    NoticeBanner(
                        title: "These readings are from \(snapshot.updatedAt.formatted(.dateTime.month(.abbreviated).day()))",
                        detail: "Pull down to read the latest from Apple Health.",
                        systemImage: "clock.arrow.circlepath",
                        tone: .caution
                    )
                }
                if let error = model.lastError {
                    NoticeBanner(
                        title: "Couldn’t refresh",
                        detail: error,
                        systemImage: "exclamationmark.triangle",
                        tone: .critical
                    )
                }
            }
        }
    }

    private var connectPanel: some View {
        VStack(alignment: .leading, spacing: Space.s) {
            HStack(spacing: Space.s) {
                IconTile(systemImage: "heart.text.square", tint: Theme.status(.high))
                VStack(alignment: .leading, spacing: 2) {
                    Text("Connect Apple Health")
                        .font(TypeScale.headline)
                        .foregroundStyle(Theme.ink)
                    Text("Read on this iPhone. Nothing is uploaded.")
                        .font(TypeScale.caption)
                        .foregroundStyle(Theme.inkSecondary)
                }
            }
            Text("Already using Garmin? If Garmin Connect shares data to Apple Health, Baseline Ring can read the supported signals there.")
                .font(TypeScale.body)
                .foregroundStyle(Theme.inkSecondary)
                .fixedSize(horizontal: false, vertical: true)
            Button {
                Task { await model.refresh(context: context, source: .health) }
            } label: {
                Text("Allow Health Access")
                    .font(.headline)
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(.borderedProminent)
            .controlSize(.large)
            .disabled(model.isRefreshing)
        }
        .cardStyle()
    }

    // MARK: Scores

    /// Each score appears once on this screen. (Before, Readiness and Sleep were both a badge and a tile.)
    private var scores: some View {
        let layout = typeSize.isAccessibilitySize
            ? AnyLayout(VStackLayout(spacing: Space.s))
            : AnyLayout(HStackLayout(alignment: .top, spacing: Space.s))
        return VStack(alignment: .leading, spacing: Space.s) {
            SectionHeader(title: "Scores", subtitle: "Measured against your own baseline.")
            layout {
                NavigationLink {
                    ReadinessDetailView()
                } label: {
                    ScoreTile(
                        title: "Readiness",
                        systemImage: "bolt.heart",
                        score: snapshot.readiness?.score,
                        caption: snapshot.readiness?.score == nil
                            ? "Not enough data"
                            : "\(snapshot.readiness?.confidence.label ?? "Low") confidence"
                    )
                }
                .buttonStyle(.plain)
                NavigationLink {
                    SleepDetailView()
                } label: {
                    ScoreTile(
                        title: "Sleep",
                        systemImage: "moon.stars",
                        score: snapshot.sleepScore?.score,
                        caption: snapshot.sleepScore?.score == nil
                            ? "Not enough nights"
                            : (snapshot.sleepScore?.usedStages == true ? "With sleep stages" : "From duration")
                    )
                }
                .buttonStyle(.plain)
                NavigationLink {
                    ActivityDetailView()
                } label: {
                    ScoreTile(
                        title: "Activity",
                        systemImage: "flame",
                        score: snapshot.activityLoad.map { Int($0.value.rounded()) },
                        caption: snapshot.activityLoad == nil ? "Not enough data" : "Latest full day",
                        tint: Theme.status(.info)
                    )
                }
                .buttonStyle(.plain)
            }
            .fixedSize(horizontal: false, vertical: true)
        }
    }

    private var footerLines: [String] {
        var lines = ["Based on your personal baseline. Not a diagnosis."]
        if snapshot.hasBeenWritten {
            lines.append("Last refreshed \(snapshot.updatedAt.formatted(date: .abbreviated, time: .shortened))")
        }
        return lines
    }
}

#if DEBUG
#Preview("Today · off baseline") {
    TodayView().previewHost(.offBaseline)
}

#Preview("Today · all clear") {
    TodayView().previewHost(.clear)
}

#Preview("Today · old data") {
    TodayView().previewHost(.stale)
}

#Preview("Today · first launch") {
    TodayView().previewHost(.empty)
}
#endif
