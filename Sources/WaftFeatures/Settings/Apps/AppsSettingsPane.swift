import AppKit
import os
import SwiftUI
import UniformTypeIdentifiers
import WaftCore

struct AppsSettingsPane: View {
    let settings: SettingsModel
    let pro: ProModel
    let state: SettingsWindowState

    private var appIdentifiers: [String] {
        settings.settings.appModes.bundleIdentifiers
    }

    var body: some View {
        SettingsSection("Apps", subtitle: "These apps get their own mode.") {
            if appIdentifiers.isEmpty {
                EmptyRow("No apps yet")
            }

            DividedForEach(appIdentifiers, id: \.self) { bundleIdentifier in
                AppModeRow(bundleIdentifier: bundleIdentifier, settings: settings, pro: pro, state: state)
            }
            .rowTransition()
        } footer: {
            Button("Add App…", action: chooseApp)
        }
        .motion(Motion.layout, value: appIdentifiers)
    }

    private func chooseApp() {
        let panel = NSOpenPanel()
        panel.allowedContentTypes = [.application]
        panel.directoryURL = URL(filePath: "/Applications")
        panel.prompt = String(localized: "Add")

        guard panel.runModal() == .OK, let url = panel.url else { return }
        guard let bundleIdentifier = Bundle(url: url)?.bundleIdentifier else {
            Logger.settings.error("The chosen app has no bundle identifier")
            NSSound.beep()

            return
        }

        settings.settings.appModes.add(settings.settings.mode, for: bundleIdentifier)
    }
}

private struct AppModeRow: View {
    let bundleIdentifier: String
    let settings: SettingsModel
    let pro: ProModel
    let state: SettingsWindowState

    private var mode: Binding<Mode> {
        Binding(
            get: { settings.settings.mode(for: bundleIdentifier) },
            set: { mode in
                guard state.passesWaftPlusGate(isUnlocked: !pro.locks(mode)) else { return }

                settings.settings.appModes.set(mode, for: bundleIdentifier)
            },
        )
    }

    var body: some View {
        HStack(spacing: Metrics.iconLabelSpacing) {
            Image(nsImage: InstalledApp.icon(of: bundleIdentifier))
                .resizable()
                .frame(width: Metrics.tileSize, height: Metrics.tileSize)
                .accessibilityHidden(true)

            Text(InstalledApp.name(of: bundleIdentifier))
                .font(.rowTitle)

            Spacer(minLength: Metrics.rowSpacing)

            HStack(spacing: Metrics.controlSpacing) {
                MenuPicker("Mode", selection: mode, current: settings.settings.title(of: mode.wrappedValue)) {
                    ForEach(settings.settings.modes, id: \.self) { mode in
                        pro.optionTitle(of: mode, in: settings.settings).tag(mode)
                    }
                }

                RemoveButton(help: "Use the default mode in this app") {
                    settings.settings.appModes.set(nil, for: bundleIdentifier)
                }
            }
        }
        .settingsRowPadding()
    }
}
