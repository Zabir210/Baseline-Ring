import SwiftData
import SwiftUI
import BaselineCore

struct TodayView: View {
    @Environment(AppModel.self) private var model
    @Environment(\.modelContext) private var context
    @Environment(\.dynamicTypeSize) private var typeSize

    private var snapshot: BaselineSnapshot { model.snapshot }
    private let paper = Color(red: 0.045, green: 0.085, blue: 0.074)
    private let surface = Color(red: 0.086, green: 0.146, blue: 0.127)
    private let moss = Color(red: 0.65, green: 0.85, blue: 0.73)
    private let mint = Color(red: 0.72, green: 0.91, blue: 0.79)
    private let forest = Color(red: 0.055, green: 0.15, blue: 0.12)

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                masthead
                VStack(spacing: 10) {
                    briefing
                    if snapshot.isExample {
                        notice("Sample data", detail: "This is an example, not your health data.", icon: "flask")
                    }
                    if let error = model.lastError {
                        notice("Couldn’t refresh", detail: error, icon: "arrow.clockwise")
                    }
                }
                if !snapshot.isExample && (!snapshot.hasBeenWritten || !model.didRequestHealthAccess) {
                    connectPanel
                }
                scores
                signals
                journal
                VStack(alignment: .leading, spacing: 5) {
                    Text("Based on your personal baseline. Not a diagnosis.")
                    if snapshot.hasBeenWritten {
                        Text("Last refreshed \(snapshot.updatedAt.formatted(date: .abbreviated, time: .shortened))")
                    }
                }
                .font(.footnote)
                .foregroundStyle(.secondary)
            }
            .frame(maxWidth: 600)
            .padding(.horizontal, 20)
            .padding(.bottom, 28)
            .frame(maxWidth: .infinity)
        }
        .background(paper.ignoresSafeArea())
        .navigationTitle("Today")
        .navigationBarTitleDisplayMode(.inline)
        .toolbarBackground(paper, for: .navigationBar)
        .toolbarBackground(.visible, for: .navigationBar)
        .toolbarColorScheme(.dark, for: .navigationBar)
        .refreshable { await model.refresh(context: context, source: .health) }
        .toolbar {
            ToolbarItem(placement: .topBarLeading) {
                NavigationLink {
                    AlertsView()
                } label: {
                    Image(systemName: "bell")
                        .accessibilityLabel("Alerts")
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
        .tint(moss)
        .environment(\.colorScheme, .dark)
    }

    private var masthead: some View {
        VStack(alignment: .leading, spacing: 5) {
            Text(Date.now.formatted(.dateTime.weekday(.wide).month(.abbreviated).day()))
                .font(.subheadline.weight(.semibold).monospaced())
                .foregroundStyle(moss)
            Text("Your body, today.")
                .font(.system(.largeTitle, design: .serif).weight(.semibold))
                .accessibilityAddTraits(.isHeader)
        }
        .padding(.top, 10)
    }

    private var activePattern: PatternChangeSignal? {
        guard let signal = snapshot.patternChange, signal.isActive else { return nil }
        return signal
    }

    private var briefTitle: String {
        if !snapshot.hasBeenWritten { return "Start with a baseline." }
        if let pattern = activePattern { return pattern.headline }
        switch snapshot.overall {
        case .clear: return "Close to your usual."
        case .learning: return "Getting to know your rhythm."
        case .info, .warn, .high:
            if let metric = snapshot.drivingMetric, let observed = metric.observed, let mean = metric.mean {
                return "\(briefName(for: metric.metric)) is \(observed < mean ? "below" : "above") your usual."
            }
            return "A change worth a look."
        }
    }

    private var briefDetail: String {
        if !snapshot.hasBeenWritten {
            return "Connect Apple Health to see what your recent sleep, movement and heart data can tell you."
        }
        if let pattern = activePattern { return pattern.explanation }
        switch snapshot.overall {
        case .clear:
            return "The signals we can compare are within your personal range."
        case .learning:
            return "New readings can appear before scores do. Each signal needs enough history to establish its own baseline."
        case .info, .warn, .high:
            if let reading = snapshot.drivingMetric, let value = reading.observed, let mean = reading.mean {
                let latest = reading.metric.formatWithUnit(value)
                let usual = reading.metric.formatWithUnit(mean)
                return "Latest reading: \(latest). Your baseline: \(usual). See the signal below for more context."
            }
            return "At least one signal is outside your usual range. See the readings below for context."
        }
    }

    private func briefName(for metric: MetricKind) -> String {
        switch metric {
        case .hrv: return "HRV"
        case .rhr: return "Resting heart rate"
        case .sleep: return "Sleep duration"
        case .steps: return "Step count"
        }
    }

    private var briefing: some View {
        VStack(alignment: .leading, spacing: 15) {
            HStack(spacing: 8) {
                Image(systemName: "waveform.path")
                    .accessibilityHidden(true)
                Text("BODY BRIEF")
                    .tracking(1.8)
                Spacer(minLength: 0)
                if model.isRefreshing {
                    ProgressView()
                        .tint(mint)
                        .accessibilityLabel("Refreshing")
                }
            }
            .font(.caption.weight(.semibold).monospaced())
            .foregroundStyle(mint)
            bodyMap
            Text(briefTitle)
                .font(.system(.title, design: .serif).weight(.medium))
                .foregroundStyle(Color.white)
                .accessibilityAddTraits(.isHeader)
            Text(briefDetail)
                .font(.subheadline)
                .foregroundStyle(Color.white.opacity(0.82))
                .fixedSize(horizontal: false, vertical: true)
            if snapshot.hasBeenWritten {
                Label(snapshot.overall.label, systemImage: statusSymbol)
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(mint)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 7)
                    .background(mint.opacity(0.12), in: Capsule())
            }
        }
        .padding(21)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background {
            RoundedRectangle(cornerRadius: 26).fill(
                LinearGradient(colors: [forest, Color(red: 0.055, green: 0.20, blue: 0.16)], startPoint: .topLeading, endPoint: .bottomTrailing)
            )
        }
        .overlay(alignment: .topTrailing) {
            ContourMark()
                .stroke(mint.opacity(0.14), lineWidth: 1)
                .frame(width: 138, height: 120)
                .clipped()
                .allowsHitTesting(false)
                .accessibilityHidden(true)
        }
        .clipShape(RoundedRectangle(cornerRadius: 26))
        .overlay {
            RoundedRectangle(cornerRadius: 26).strokeBorder(mint.opacity(0.10))
                .allowsHitTesting(false)
                .accessibilityHidden(true)
        }
    }

    private var hrv: MetricSnapshot? {
        snapshot.metrics.first { $0.metric == .hrv }
    }

    private var hrvValue: String? {
        hrv?.observed.map { MetricKind.hrv.formatWithUnit($0) }
    }

    private var hrvBaseline: String? {
        hrv?.mean.map { MetricKind.hrv.formatWithUnit($0) }
    }

    private var bodyMap: some View {
        ViewThatFits(in: .horizontal) {
            if !typeSize.isAccessibilitySize {
                HStack(spacing: 7) {
                    VStack(spacing: 32) { hrvBadge; sleepBadge }
                        .frame(minWidth: 86, maxWidth: 122)
                        .padding(.top, 22)
                    bodyFigure
                        .frame(minWidth: 76, idealWidth: 106, maxWidth: 130)
                        .frame(height: 205)
                        .layoutPriority(1)
                    VStack(spacing: 32) { readinessBadge; baselineBadge }
                        .frame(minWidth: 86, maxWidth: 122)
                        .padding(.bottom, 14)
                }
                .padding(.vertical, 3)
                .frame(maxWidth: .infinity)
            }
            VStack(spacing: 10) {
                bodyFigure.frame(width: 114, height: 185)
                ViewThatFits(in: .horizontal) {
                    VStack(spacing: 8) {
                        HStack(spacing: 8) { hrvBadge; readinessBadge }
                        HStack(spacing: 8) { sleepBadge; baselineBadge }
                    }
                    VStack(spacing: 8) {
                        hrvBadge
                        readinessBadge
                        sleepBadge
                        baselineBadge
                    }
                }
            }
            .frame(maxWidth: .infinity)
        }
    }

    private var bodyFigure: some View {
        ZStack {
            Ellipse()
                .fill(mint.opacity(0.23))
                .frame(width: 62, height: 12)
                .blur(radius: 8)
                .frame(maxHeight: .infinity, alignment: .bottom)
            BodySilhouette()
                .fill(.linearGradient(colors: [mint.opacity(0.29), .black.opacity(0.62), mint.opacity(0.19)],
                                      startPoint: .topLeading, endPoint: .bottomTrailing))
            BodySilhouette()
                .stroke(mint.opacity(0.55), lineWidth: 3)
                .blur(radius: 4)
            BodySilhouette()
                .stroke(mint.opacity(0.91), lineWidth: 1.05)
            BodyContours()
                .stroke(mint.opacity(0.30), style: StrokeStyle(lineWidth: 0.65, lineCap: .round))
        }
        .accessibilityHidden(true)
        .allowsHitTesting(false)
    }

    private var hrvBadge: some View {
        NavigationLink {
            MetricDetailView(metric: .hrv)
        } label: { badge("HRV", value: hrvValue) }
        .buttonStyle(.plain)
    }

    private var readinessBadge: some View {
        NavigationLink {
            ReadinessDetailView()
        } label: { badge("Readiness", value: snapshot.readiness?.score.map { String($0) }) }
        .buttonStyle(.plain)
    }

    private var sleepBadge: some View {
        NavigationLink {
            SleepDetailView()
        } label: { badge("Sleep", value: snapshot.sleepScore?.score.map { String($0) }) }
        .buttonStyle(.plain)
    }

    private var baselineBadge: some View {
        NavigationLink {
            MetricDetailView(metric: .hrv)
        } label: { badge("Baseline HRV", value: hrvBaseline) }
        .buttonStyle(.plain)
    }

    private func badge(_ title: String, value: String?) -> some View {
        VStack(alignment: .leading, spacing: 3) {
            Text(title.uppercased())
                .font(.caption2.weight(.semibold).monospaced())
                .foregroundStyle(mint)
                .fixedSize(horizontal: false, vertical: true)
            Text(value ?? "—")
                .font(.system(.title3, design: .monospaced).weight(.semibold))
                .foregroundStyle(.white)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(.horizontal, 8)
        .padding(.vertical, 7)
        .frame(maxWidth: .infinity, minHeight: 53, alignment: .leading)
        .background(Color(red: 0.060, green: 0.143, blue: 0.122), in: RoundedRectangle(cornerRadius: 13))
        .overlay {
            RoundedRectangle(cornerRadius: 13)
                .strokeBorder(mint.opacity(0.49))
                .allowsHitTesting(false)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(title)
        .accessibilityValue(value ?? "No reading yet")
    }

    private var statusSymbol: String {
        switch snapshot.overall {
        case .clear: return "checkmark"
        case .learning: return "circle.dotted"
        case .info, .warn, .high: return "waveform.path.ecg"
        }
    }

    private var connectPanel: some View {
        VStack(alignment: .leading, spacing: 9) {
            Label("Connect Apple Health", systemImage: "heart.text.square")
                .font(.headline)
                .foregroundStyle(moss)
            Text("Already using Garmin? If Garmin Connect shares data to Apple Health, Baseline Ring can read the supported signals there. This view doesn’t send your readings to an AI service.")
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)
            Button("Allow Health Access") {
                Task { await model.refresh(context: context, source: .health) }
            }
            .buttonStyle(.borderedProminent)
            .disabled(model.isRefreshing)
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(surface, in: RoundedRectangle(cornerRadius: 18))
    }

    private var scores: some View {
        VStack(alignment: .leading, spacing: 10) {
            sectionHeading("Recovery")
            if typeSize.isAccessibilitySize {
                VStack(spacing: 10) { readinessLink; sleepLink }
            } else {
                HStack(alignment: .top, spacing: 10) { readinessLink; sleepLink }
            }
        }
    }

    private var readinessLink: some View {
        NavigationLink {
            ReadinessDetailView()
        } label: {
            scoreTile("Readiness", icon: "waveform", score: snapshot.readiness?.score,
                      detail: snapshot.readiness?.score == nil ? "Not enough data" : "\(snapshot.readiness?.confidence.label ?? "Low") confidence")
        }
        .buttonStyle(.plain)
    }

    private var sleepLink: some View {
        NavigationLink {
            SleepDetailView()
        } label: {
            scoreTile("Sleep", icon: "moon.stars", score: snapshot.sleepScore?.score,
                      detail: snapshot.sleepScore?.score == nil ? "Not enough data" : (snapshot.sleepScore?.usedStages == true ? "Includes stages" : "Based on duration"))
        }
        .buttonStyle(.plain)
    }

    private func scoreTile(_ title: String, icon: String, score: Int?, detail: String) -> some View {
        VStack(alignment: .leading, spacing: 9) {
            HStack(alignment: .firstTextBaseline, spacing: 6) {
                Image(systemName: icon).foregroundStyle(moss).accessibilityHidden(true)
                Text(title).foregroundStyle(.primary)
            }
            .font(.subheadline.weight(.semibold))
            if let score {
                Text("\(score)")
                    .font(.system(.largeTitle, design: .monospaced).weight(.medium))
                    .foregroundStyle(.primary)
                    .accessibilityLabel("\(score) out of 100")
            } else {
                Image(systemName: "minus")
                    .font(.largeTitle.weight(.light))
                    .foregroundStyle(.secondary)
                    .accessibilityHidden(true)
            }
            Text(detail)
                .font(.footnote)
                .foregroundStyle(.secondary)
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(surface, in: RoundedRectangle(cornerRadius: 18))
        .contentShape(RoundedRectangle(cornerRadius: 18))
        .accessibilityElement(children: .combine)
    }

    private var signals: some View {
        VStack(alignment: .leading, spacing: 10) {
            sectionHeading("Your signals")
            VStack(spacing: 0) {
                ForEach(Array(snapshot.metrics.enumerated()), id: \.element.id) { index, metric in
                    if index != 0 { Divider().padding(.leading, 53) }
                    NavigationLink {
                        MetricDetailView(metric: metric.metric)
                    } label: {
                        signalRow(metric)
                    }
                    .buttonStyle(.plain)
                }
            }
            .background(surface, in: RoundedRectangle(cornerRadius: 18))
        }
    }

    private func signalRow(_ reading: MetricSnapshot) -> some View {
        HStack(spacing: 11) {
            Image(systemName: icon(for: reading.metric))
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(moss)
                .frame(width: 30, height: 32)
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 4) {
                Text(reading.metric.displayName)
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(.primary)
                if let observed = reading.observed {
                    Text(reading.metric.formatWithUnit(observed))
                        .font(.body.monospacedDigit().weight(.medium))
                        .foregroundStyle(.primary)
                    if let day = reading.observedDay {
                        Text(day.formatted(.dateTime.month(.abbreviated).day()))
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                } else {
                    Text("No reading yet").font(.footnote).foregroundStyle(.secondary)
                }
                if let baseline = reading.mean {
                    Text("Usual \(reading.metric.formatWithUnit(baseline))")
                        .font(.footnote).foregroundStyle(.secondary)
                }
            }
            Spacer(minLength: 2)
            Image(systemName: "chevron.right")
                .font(.caption.weight(.semibold))
                .foregroundStyle(.secondary)
                .accessibilityHidden(true)
        }
        .padding(.horizontal, 13)
        .padding(.vertical, 12)
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
    }

    private var journal: some View {
        NavigationLink {
            JournalView()
        } label: {
            HStack(alignment: .top, spacing: 11) {
                Image(systemName: "book.closed")
                    .foregroundStyle(moss)
                    .accessibilityHidden(true)
                VStack(alignment: .leading, spacing: 5) {
                    Text("Journal").font(.headline).foregroundStyle(.primary)
                    Text("Tag a day and see what tends to change afterward.")
                        .font(.subheadline).foregroundStyle(.secondary)
                }
                Spacer(minLength: 0)
                Image(systemName: "chevron.right")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(.secondary)
                    .accessibilityHidden(true)
            }
            .padding(16)
            .background(surface, in: RoundedRectangle(cornerRadius: 18))
            .contentShape(RoundedRectangle(cornerRadius: 18))
        }
        .buttonStyle(.plain)
    }

    private func notice(_ title: String, detail: String, icon: String) -> some View {
        Label {
            VStack(alignment: .leading, spacing: 3) {
                Text(title).font(.subheadline.weight(.semibold))
                Text(detail).font(.footnote).foregroundStyle(.secondary)
            }
        } icon: {
            Image(systemName: icon).foregroundStyle(moss)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(13)
        .background(surface, in: RoundedRectangle(cornerRadius: 13))
    }

    private func sectionHeading(_ title: String) -> some View {
        Text(title)
            .font(.system(.title2, design: .serif).weight(.semibold))
            .accessibilityAddTraits(.isHeader)
    }

    private func icon(for signal: MetricKind) -> String {
        switch signal {
        case .hrv: return "waveform.path"
        case .rhr: return "heart"
        case .sleep: return "moon"
        case .steps: return "figure.walk"
        }
    }
}

private struct ContourMark: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        for index in 0..<6 {
            let offset = CGFloat(index) * 12
            path.addEllipse(in: CGRect(
                x: rect.minX + offset,
                y: rect.minY - 68 + offset * 0.73,
                width: 206 - offset,
                height: 166 - offset * 0.64
            ))
        }
        return path
    }
}

/// Decorative vector illustration. It does not represent the wearer's anatomy or sensor locations.
private struct BodySilhouette: Shape {
    func path(in rect: CGRect) -> Path {
        let scale = min(rect.width / 100, rect.height / 200)
        let transform = CGAffineTransform(a: scale, b: 0, c: 0, d: scale,
            tx: rect.midX - 50 * scale, ty: rect.midY - 100 * scale)
        var body = Path()
        body.move(to: CGPoint(x: 50, y: 4))
        body.addQuadCurve(to: CGPoint(x: 62, y: 17), control: CGPoint(x: 62, y: 4))
        body.addQuadCurve(to: CGPoint(x: 58, y: 32), control: CGPoint(x: 63, y: 27))
        body.addQuadCurve(to: CGPoint(x: 66, y: 40), control: CGPoint(x: 58, y: 37))
        body.addQuadCurve(to: CGPoint(x: 78, y: 52), control: CGPoint(x: 76, y: 41))
        body.addQuadCurve(to: CGPoint(x: 82, y: 75), control: CGPoint(x: 82, y: 62))
        body.addQuadCurve(to: CGPoint(x: 88, y: 96), control: CGPoint(x: 87, y: 86))
        body.addQuadCurve(to: CGPoint(x: 89, y: 109), control: CGPoint(x: 93, y: 105))
        body.addQuadCurve(to: CGPoint(x: 83, y: 103), control: CGPoint(x: 86, y: 113))
        body.addQuadCurve(to: CGPoint(x: 76, y: 89), control: CGPoint(x: 77, y: 99))
        body.addLine(to: CGPoint(x: 71, y: 68))
        body.addQuadCurve(to: CGPoint(x: 65, y: 87), control: CGPoint(x: 64, y: 78))
        body.addQuadCurve(to: CGPoint(x: 69, y: 105), control: CGPoint(x: 70, y: 95))
        body.addQuadCurve(to: CGPoint(x: 65, y: 142), control: CGPoint(x: 68, y: 127))
        body.addQuadCurve(to: CGPoint(x: 66, y: 163), control: CGPoint(x: 67, y: 151))
        body.addLine(to: CGPoint(x: 62, y: 187))
        body.addQuadCurve(to: CGPoint(x: 64, y: 195), control: CGPoint(x: 63, y: 191))
        body.addQuadCurve(to: CGPoint(x: 54, y: 196), control: CGPoint(x: 64, y: 199))
        body.addQuadCurve(to: CGPoint(x: 54, y: 178), control: CGPoint(x: 52, y: 194))
        body.addLine(to: CGPoint(x: 53, y: 149))
        body.addQuadCurve(to: CGPoint(x: 51, y: 120), control: CGPoint(x: 51, y: 132))
        body.addQuadCurve(to: CGPoint(x: 49, y: 120), control: CGPoint(x: 50, y: 117))
        body.addQuadCurve(to: CGPoint(x: 47, y: 149), control: CGPoint(x: 49, y: 132))
        body.addLine(to: CGPoint(x: 46, y: 178))
        body.addQuadCurve(to: CGPoint(x: 46, y: 196), control: CGPoint(x: 48, y: 194))
        body.addQuadCurve(to: CGPoint(x: 36, y: 195), control: CGPoint(x: 36, y: 199))
        body.addQuadCurve(to: CGPoint(x: 38, y: 187), control: CGPoint(x: 37, y: 191))
        body.addLine(to: CGPoint(x: 34, y: 163))
        body.addQuadCurve(to: CGPoint(x: 35, y: 142), control: CGPoint(x: 33, y: 151))
        body.addQuadCurve(to: CGPoint(x: 31, y: 105), control: CGPoint(x: 32, y: 127))
        body.addQuadCurve(to: CGPoint(x: 35, y: 87), control: CGPoint(x: 30, y: 95))
        body.addQuadCurve(to: CGPoint(x: 29, y: 68), control: CGPoint(x: 36, y: 78))
        body.addLine(to: CGPoint(x: 24, y: 89))
        body.addQuadCurve(to: CGPoint(x: 17, y: 103), control: CGPoint(x: 23, y: 99))
        body.addQuadCurve(to: CGPoint(x: 11, y: 109), control: CGPoint(x: 14, y: 113))
        body.addQuadCurve(to: CGPoint(x: 12, y: 96), control: CGPoint(x: 7, y: 105))
        body.addQuadCurve(to: CGPoint(x: 18, y: 75), control: CGPoint(x: 13, y: 86))
        body.addQuadCurve(to: CGPoint(x: 22, y: 52), control: CGPoint(x: 18, y: 62))
        body.addQuadCurve(to: CGPoint(x: 34, y: 40), control: CGPoint(x: 24, y: 41))
        body.addQuadCurve(to: CGPoint(x: 42, y: 32), control: CGPoint(x: 42, y: 37))
        body.addQuadCurve(to: CGPoint(x: 38, y: 17), control: CGPoint(x: 37, y: 27))
        body.addQuadCurve(to: CGPoint(x: 50, y: 4), control: CGPoint(x: 38, y: 4))
        body.closeSubpath()
        return body.applying(transform)
    }
}

private struct BodyContours: Shape {
    func path(in rect: CGRect) -> Path {
        let scale = min(rect.width / 100, rect.height / 200)
        let transform = CGAffineTransform(a: scale, b: 0, c: 0, d: scale,
            tx: rect.midX - 50 * scale, ty: rect.midY - 100 * scale)
        var shape = Path()
        shape.move(to: CGPoint(x: 40, y: 26))
        shape.addQuadCurve(to: CGPoint(x: 60, y: 26), control: CGPoint(x: 50, y: 43))
        shape.move(to: CGPoint(x: 28, y: 49))
        shape.addQuadCurve(to: CGPoint(x: 50, y: 51), control: CGPoint(x: 39, y: 46))
        shape.addQuadCurve(to: CGPoint(x: 72, y: 49), control: CGPoint(x: 61, y: 46))
        shape.move(to: CGPoint(x: 35, y: 86))
        shape.addQuadCurve(to: CGPoint(x: 65, y: 86), control: CGPoint(x: 50, y: 97))
        shape.move(to: CGPoint(x: 50, y: 55))
        shape.addLine(to: CGPoint(x: 50, y: 85))
        shape.move(to: CGPoint(x: 38, y: 144))
        shape.addQuadCurve(to: CGPoint(x: 39, y: 180), control: CGPoint(x: 44, y: 162))
        shape.move(to: CGPoint(x: 62, y: 144))
        shape.addQuadCurve(to: CGPoint(x: 61, y: 180), control: CGPoint(x: 56, y: 162))
        return shape.applying(transform)
    }
}
