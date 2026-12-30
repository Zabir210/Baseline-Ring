import SwiftUI
import SwiftData
import BaselineCore

struct AlertsView: View {
    @Environment(\.modelContext) private var context
    @Query(sort: \AnomalyAlert.createdAt, order: .reverse) private var alerts: [AnomalyAlert]

    private var openAlerts: [AnomalyAlert] { alerts.filter { !$0.acknowledged } }
    private var doneAlerts: [AnomalyAlert] { alerts.filter(\.acknowledged) }

    var body: some View {
        Group {
            if alerts.isEmpty {
                ContentUnavailableView {
                    Label("No pattern breaks", systemImage: "checkmark.seal")
                } description: {
                    Text("When a signal leaves your usual range, it shows up here. \(AlertCopy.footer)")
                }
                .screenBackground()
            } else {
                List {
                    if !openAlerts.isEmpty {
                        Section {
                            ForEach(openAlerts) { row($0) }
                        } header: {
                            Text("Open")
                        } footer: {
                            Text("Swipe left to acknowledge.")
                        }
                        .listRowBackground(Theme.surface)
                    }
                    if !doneAlerts.isEmpty {
                        Section("Acknowledged") {
                            ForEach(doneAlerts) { row($0) }
                        }
                        .listRowBackground(Theme.surface)
                    }
                    Section {
                        Text(AlertCopy.footer)
                            .font(TypeScale.caption)
                            .foregroundStyle(Theme.inkTertiary)
                    }
                    .listRowBackground(Color.clear)
                }
                .themedList()
            }
        }
        .navigationTitle("Alerts")
    }

    private func row(_ alert: AnomalyAlert) -> some View {
        AlertCard(alert: alert)
            .padding(.vertical, Space.xxs)
            .swipeActions {
                Button(alert.acknowledged ? "Restore" : "Acknowledge") {
                    alert.acknowledged.toggle()
                    try? context.save()
                }
                .tint(alert.acknowledged ? .gray : Theme.accent)
            }
    }
}

#if DEBUG
#Preview("Alerts") { AlertsView().previewHost(.offBaseline) }
#endif
