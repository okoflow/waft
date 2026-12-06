import SwiftUI
import WaftCore

struct PermissionRow: View {
    let permission: Permission
    let monitor: PermissionMonitor
    var description: LocalizedStringKey?
    var offersRequest = true
    var relaunch: (() -> Void)?

    private var isGranted: Bool {
        monitor.status(of: permission).isGranted
    }

    private var needsReAdding: Bool {
        guard permission == .accessibility, !isGranted, offersRequest, relaunch != nil else { return false }

        return monitor.needsAccessibilityReAdded
    }

    var body: some View {
        HStack(spacing: Metrics.rowSpacing) {
            label

            Spacer(minLength: 0)

            HStack(spacing: Metrics.controlSpacing) {
                accessory
            }
            .font(.rowTitle)
            .motion(Motion.feedback, value: isGranted)
        }
        .settingsRowPadding()
        .motion(Motion.layout, value: needsReAdding)
    }

    @ViewBuilder
    private var label: some View {
        if needsReAdding {
            HStack(alignment: .firstTextBaseline, spacing: Metrics.inlineSpacing) {
                Image(systemName: "exclamationmark.triangle.fill")
                    .foregroundStyle(Palette.warning)
                    .accessibilityHidden(true)

                RowLabel(
                    title: .verbatim(permission.title),
                    description: "macOS doesn't count Waft yet. In System Settings, remove Waft with − and add it again.",
                )
            }
        } else {
            RowLabel(title: .verbatim(permission.title), description: description)
        }
    }

    @ViewBuilder
    private var accessory: some View {
        switch (isGranted, offersRequest) {
        case (true, _):
            Image(systemName: "checkmark.circle.fill")
                .foregroundStyle(Palette.success)
                .modifier(CheckmarkAppear())
                .accessibilityHidden(true)

            Text("Allowed")
                .foregroundStyle(Palette.secondaryText)
                .transition(.opacity)

        case (false, true):
            if needsReAdding, let relaunch {
                Button("Open Settings…") {
                    Task { await monitor.request(permission) }
                }
                .transition(.opacity)

                Button("Relaunch", action: relaunch)
                    .transition(.opacity)
            } else {
                Button("Allow…") {
                    Task { await monitor.request(permission) }
                }
                .transition(.opacity)
            }

        case (false, false):
            Text("Not allowed yet")
                .foregroundStyle(Palette.secondaryText)
                .transition(.opacity)
        }
    }
}
