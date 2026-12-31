import SwiftUI
import SwiftData
import BaselineCore

struct SettingsView: View {
    @Environment(AppModel.self) private var model
    @Environment(\.modelContext) private var context
    @State private var windowDays = BaselineParameters.defaultWindowDays
    @State private var zWarn = 2.0
    @State private var zHigh = 3.0
    @State private var notificationsEnabled = false
    @State private var loaded = false

    var body: some View {
        Form {
            Section {
                Picker("Days", selection: $windowDays) {
                    Text("14 days").tag(14)
                    Text("21 days").tag(21)
                    Text("30 days").tag(30)
                }
                .pickerStyle(.segmented)
            } header: {
                Text("Baseline window")
            } footer: {
                Text("How many recent days make up “your usual.”")
            }
            .listRowBackground(Theme.surface)

            Section {
                Stepper(value: $zWarn, in: 1...4, step: 0.1) {
                    settingRow("Notable", value: String(format: "%.1fσ", zWarn), systemImage: "exclamationmark", tint: Theme.status(.warn))
                }
                Stepper(value: $zHigh, in: 1.5...5, step: 0.1) {
                    settingRow("Strong break", value: String(format: "%.1fσ", zHigh), systemImage: "exclamationmark.2", tint: Theme.status(.high))
                }
            } header: {
                Text("Sensitivity")
            } footer: {
                Text("How far from your usual a reading has to be before it’s flagged.")
            }
            .listRowBackground(Theme.surface)

            Section("Notifications") {
                Toggle(isOn: $notificationsEnabled) {
                    Label("Pattern notifications", systemImage: "bell.badge")
                }
            }
            .listRowBackground(Theme.surface)

            Section {
                Button {
                    Task { await model.refresh(context: context, source: .health) }
                } label: {
                    Label("Rebuild from Health", systemImage: "arrow.clockwise.heart")
                }
                .disabled(model.isRefreshing)
                Button {
                    Task { await model.refresh(context: context, source: .example) }
                } label: {
                    Label("Load example pattern", systemImage: "flask")
                }
                .disabled(model.isRefreshing)
            } header: {
                Text("Data")
            } footer: {
                Text("Example pattern replaces stored days with a fake series so you can read the alert copy. It is not your health data.")
            }
            .listRowBackground(Theme.surface)

            if let note = model.storageNote {
                Section("Storage") {
                    Text(note)
                        .font(TypeScale.caption)
                }
                .listRowBackground(Theme.surface)
            }

            #if DEBUG
            Section {
                NavigationLink {
                    ComponentGalleryView()
                } label: {
                    Label("Component gallery", systemImage: "square.grid.2x2")
                }
            } header: {
                Text("Design")
            } footer: {
                Text("Every UI component in each of its states. Debug builds only.")
            }
            .listRowBackground(Theme.surface)
            #endif

            Section {
                Text("Personal pattern signal — not a diagnosis. Baseline Ring does not give medical advice, and it does not upload your health data.")
                    .font(TypeScale.caption)
                    .foregroundStyle(Theme.inkTertiary)
            }
            .listRowBackground(Color.clear)
        }
        .themedList()
        .navigationTitle("Settings")
        .onAppear(perform: load)
        .onChange(of: windowDays) { _, _ in persist() }
        .onChange(of: zWarn) { _, _ in persist() }
        .onChange(of: zHigh) { _, _ in persist() }
        .onChange(of: notificationsEnabled) { _, _ in persist() }
    }

    private func settingRow(_ title: String, value: String, systemImage: String, tint: Color) -> some View {
        HStack(spacing: Space.s) {
            IconTile(systemImage: systemImage, tint: tint, size: 28)
            Text(title)
            Spacer()
            Text(value)
                .font(TypeScale.metricSmall)
                .foregroundStyle(Theme.inkSecondary)
        }
    }

    private func load() {
        let settings = BaselineStore.ensureSettings(in: context)
        windowDays = settings.baselineWindowDays
        zWarn = settings.zWarn
        zHigh = settings.zHigh
        notificationsEnabled = settings.notificationsEnabled
        loaded = true
    }

    private func persist() {
        guard loaded else { return }
        if zHigh < zWarn {
            zHigh = zWarn
        }
        let settings = BaselineStore.ensureSettings(in: context)
        let parameters = BaselineParameters(windowDays: windowDays, zWarn: zWarn, zHigh: zHigh)
        let unchanged = settings.baselineWindowDays == parameters.windowDays
            && abs(settings.zWarn - parameters.zWarn) < 0.001
            && abs(settings.zHigh - parameters.zHigh) < 0.001
            && settings.notificationsEnabled == notificationsEnabled
        guard !unchanged else { return }
        Task {
            await model.updateSettings(
                windowDays: windowDays,
                zWarn: zWarn,
                zHigh: zHigh,
                notificationsEnabled: notificationsEnabled,
                context: context
            )
        }
    }
}

#if DEBUG
#Preview("Settings") { SettingsView().previewHost(.offBaseline) }
#endif
