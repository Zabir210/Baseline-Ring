import SwiftUI
import SwiftData
import Charts
import BaselineCore

struct MetricDetailView: View {
    var metric: MetricKind
    @Environment(AppModel.self) private var model
    @Query(sort: \DailyMetric.day) private var daily: [DailyMetric]
    @Query(sort: \AnomalyAlert.day, order: .reverse) private var alerts: [AnomalyAlert]

    private var reading: MetricSnapshot {
        model.snapshot.metrics.first { $0.metric == metric } ?? .learning(metric)
    }

    private var points: [DailyMetric] {
        daily.filter { $0.metricKind == metric }
    }

    private var metricAlerts: [AnomalyAlert] {
        alerts.filter { $0.metricKind == metric }
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Space.xl) {
                header
                StatGrid(items: stats)
                chartCard
                if !metricAlerts.isEmpty {
                    VStack(alignment: .leading, spacing: Space.s) {
                        SectionHeader(title: "Alerts")
                        ForEach(metricAlerts) { alert in
                            AlertCard(alert: alert)
                                .cardStyle(padding: Space.m, radius: Radius.tile)
                        }
                    }
                }
                DisclaimerFooter(lines: [AlertCopy.footer])
            }
            .padding(.horizontal, Space.l)
            .padding(.vertical, Space.m)
            .frame(maxWidth: 600)
            .frame(maxWidth: .infinity)
        }
        .screenBackground()
        .navigationTitle(metric.displayName)
        .navigationBarTitleDisplayMode(.inline)
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: Space.s) {
            HStack(alignment: .center, spacing: Space.s) {
                IconTile(systemImage: metric.symbol, tint: Theme.status(reading.status), size: 40)
                VStack(alignment: .leading, spacing: 2) {
                    Eyebrow(metric.longName)
                    if let day = reading.observedDay {
                        Text(day.formatted(.dateTime.weekday(.abbreviated).month(.abbreviated).day()))
                            .font(TypeScale.caption)
                            .foregroundStyle(Theme.inkSecondary)
                    }
                }
                Spacer(minLength: 0)
                StatusPill(status: reading.status)
            }
            HStack(alignment: .firstTextBaseline, spacing: Space.xs) {
                Text(reading.observed.map { metric.format($0) } ?? "—")
                    .font(.system(size: 52, weight: .semibold, design: .rounded).monospacedDigit())
                    .foregroundStyle(Theme.ink)
                if reading.observed != nil, !metric.unitSuffix.isEmpty {
                    Text(metric.unitSuffix)
                        .font(TypeScale.headline)
                        .foregroundStyle(Theme.inkSecondary)
                }
                Spacer(minLength: 0)
                if let mean = reading.mean {
                    Text("usual \(metric.display(mean))")
                        .font(TypeScale.body)
                        .foregroundStyle(Theme.inkSecondary)
                }
            }
            .accessibilityElement(children: .combine)
            if let sentence = reading.sentence {
                Text(sentence)
                    .font(TypeScale.body)
                    .foregroundStyle(Theme.ink)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .cardStyle(padding: Space.l)
    }

    private var stats: [StatItem] {
        [
            StatItem(label: "Baseline", value: reading.mean.map { metric.display($0) } ?? "—"),
            StatItem(label: "Spread (σ)", value: reading.stddev.map { metric.display($0) } ?? "—"),
            StatItem(label: "z-score", value: reading.zScore.map { String(format: "%+.2f", $0) } ?? "—"),
            StatItem(label: "Days in window", value: "\(reading.sampleCount)")
        ]
    }

    private var chartCard: some View {
        VStack(alignment: .leading, spacing: Space.s) {
            SectionHeader(title: "Recent days", subtitle: reading.mean == nil ? nil : "Shaded band is your usual range (±1σ).")
            Group {
                if points.isEmpty {
                    ContentUnavailableView(
                        "No days stored yet",
                        systemImage: "chart.xyaxis.line",
                        description: Text("Days appear here after a refresh.")
                    )
                    .frame(height: 200)
                } else {
                    MetricTrendChart(
                        points: points.map { TrendPoint(day: $0.day, value: $0.value) },
                        mean: reading.mean,
                        stddev: reading.stddev,
                        tint: Theme.status(reading.status == .learning ? .clear : reading.status),
                        label: metric.displayName
                    )
                    .frame(height: 200)
                }
            }
            .cardStyle()
        }
    }
}

// MARK: - Trend chart

struct TrendPoint: Identifiable {
    var day: Date
    var value: Double
    var id: Date { day }
}

/// Line of daily values over a shaded ±1σ band and a dashed baseline.
struct MetricTrendChart: View {
    var points: [TrendPoint]
    var mean: Double?
    var stddev: Double?
    var tint: Color
    var label: String

    var body: some View {
        Chart {
            if let mean, let stddev, let first = points.first?.day, let last = points.last?.day {
                RectangleMark(
                    xStart: .value("Start", first),
                    xEnd: .value("End", last),
                    yStart: .value("Low", mean - stddev),
                    yEnd: .value("High", mean + stddev)
                )
                .foregroundStyle(Theme.accent.opacity(0.12))
            }
            if let mean {
                RuleMark(y: .value("Baseline", mean))
                    .foregroundStyle(Theme.inkTertiary)
                    .lineStyle(StrokeStyle(lineWidth: 1, dash: [4, 4]))
            }
            ForEach(points) { point in
                LineMark(
                    x: .value("Day", point.day),
                    y: .value(label, point.value)
                )
                .foregroundStyle(Theme.accent)
                .interpolationMethod(.monotone)
                .lineStyle(StrokeStyle(lineWidth: 2, lineCap: .round))
            }
            if let latest = points.last {
                PointMark(
                    x: .value("Day", latest.day),
                    y: .value(label, latest.value)
                )
                .foregroundStyle(tint)
                .symbolSize(90)
            }
        }
        .chartYScale(domain: .automatic(includesZero: false))
        .chartXAxis {
            AxisMarks(values: .stride(by: .day, count: 7)) { _ in
                AxisGridLine().foregroundStyle(Theme.hairline)
                AxisValueLabel(format: .dateTime.month(.abbreviated).day())
            }
        }
        .chartYAxis {
            AxisMarks(position: .leading) { _ in
                AxisGridLine().foregroundStyle(Theme.hairline)
                AxisValueLabel()
            }
        }
        .accessibilityLabel("\(label) over recent days")
    }
}

// MARK: - Alert card

struct AlertCard: View {
    var alert: AnomalyAlert

    var body: some View {
        HStack(alignment: .top, spacing: Space.s) {
            IconTile(systemImage: alert.metricKind.symbol, tint: Theme.status(alert.severity), size: 34)
            VStack(alignment: .leading, spacing: 5) {
                HStack {
                    Text(alert.metricKind.displayName)
                        .font(TypeScale.headline)
                        .foregroundStyle(Theme.ink)
                    Spacer()
                    StatusPill(status: alert.severity)
                }
                Text(alert.message)
                    .font(TypeScale.body)
                    .foregroundStyle(Theme.ink)
                    .fixedSize(horizontal: false, vertical: true)
                HStack(spacing: Space.xs) {
                    Text(alert.day.formatted(date: .abbreviated, time: .omitted))
                    if alert.acknowledged {
                        Text("·")
                        Label("Acknowledged", systemImage: "checkmark")
                    }
                }
                .font(TypeScale.caption)
                .foregroundStyle(Theme.inkSecondary)
            }
        }
        .opacity(alert.acknowledged ? 0.7 : 1)
        .accessibilityElement(children: .combine)
    }
}

#if DEBUG
#Preview("HRV") { MetricDetailView(metric: .hrv).previewHost(.offBaseline) }
#Preview("Sleep signal") { MetricDetailView(metric: .sleep).previewHost(.offBaseline) }
#endif
