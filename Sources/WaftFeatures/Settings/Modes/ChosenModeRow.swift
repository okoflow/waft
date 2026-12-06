import SwiftUI
import WaftCore

struct ChosenModeRow: View {
    let mode: Mode
    let settings: SettingsModel
    let isLocked: Bool
    let state: SettingsWindowState

    var body: some View {
        HStack(spacing: Metrics.accessorySpacing) {
            ModeLabel(mode: mode, settings: settings.settings)

            Spacer(minLength: Metrics.rowSpacing)

            if mode.usesAI {
                Button("Edit…", action: edit)
            }
        }
        .settingsRowPadding()
    }

    private func edit() {
        guard state.passesWaftPlusGate(isUnlocked: !isLocked) else { return }

        state.editedMode = mode
    }
}
