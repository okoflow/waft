import AppKit
import os
import SwiftUI
import UniformTypeIdentifiers
import WaftCore

struct ModesSettingsPane: View {
    @Bindable var settings: SettingsModel

    let apiKeys: PerProvider<APIKeyModel>
    let shortcuts: GlobalShortcutController
    let shortcutRecorder: ShortcutRecorder
    let pro: ProModel
    let state: SettingsWindowState

    private var modeOptions: [Choice<Mode>] {
        settings.settings.modes.map { mode in
            Choice(value: mode, title: Text(settings.settings.title(of: mode)), needsWaftPlus: pro.locks(mode))
        }
    }

    var body: some View {
        if !pro.isUnlocked {
            ProGateBanner.aiModes { state.selection = .pro }
        }

        ModelSetupSection("Modes", setup: .modes, settings: settings, apiKeys: apiKeys, pro: pro, state: state) {
            ChoiceBar(options: modeOptions, selection: settings.settings.mode, select: select)
                .settingsRowPadding()

            RowDivider()

            ChosenModeRow(
                mode: settings.settings.mode,
                settings: settings,
                isLocked: pro.locks(settings.settings.mode),
                state: state,
            )
        }

        SettingsSection("Your modes", subtitle: "Write instructions once and dictate in your own style.", needsWaftPlus: true) {
            if settings.settings.customModes.isEmpty {
                EmptyRow("No modes yet")
            }

            DividedForEach(settings.settings.customModeChoices, id: \.self) { mode in
                ModeRow(mode: mode, settings: settings, isLocked: pro.locks(mode), state: state)
            }
            .rowTransition()
        } footer: {
            Button("New Mode", action: addMode)
        }
        .motion(Motion.layout, value: settings.settings.customModes)

        AppModesSection(settings: settings, pro: pro, state: state)

        SettingsSection("Shortcut", subtitle: "It works in any app.") {
            ShortcutRow(action: .modeCycle, settings: settings, shortcuts: shortcuts, recorder: shortcutRecorder)
        }
        .onDisappear(perform: shortcutRecorder.stop)

        SettingsSection("Output") {
            ToggleRow(
                "Paste into the focused field",
                isOn: $settings.settings.pastesIntoFocusedField,
                description: "When off, Waft copies the text and you paste it yourself.",
            )
        }
    }

    private func select(_ mode: Mode) {
        guard state.passesWaftPlusGate(isUnlocked: !pro.locks(mode)) else { return }

        settings.settings.mode = mode
    }

    private func addMode() {
        guard state.passesWaftPlusGate(isUnlocked: pro.isUnlocked) else { return }

        let custom = settings.settings.addCustomMode(named: String(localized: "New Mode"))

        state.editedMode = .custom(custom.id)
    }
}
