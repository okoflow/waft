import SwiftUI
import WaftCore

struct GeneralSettingsPane: View {
    private static let usageDetails = URL(literal: "https://github.com/okoflow/waft/blob/main/docs/privacy.md#usage-data")

    @Bindable var settings: SettingsModel

    let permissions: PermissionMonitor
    let interfaceLanguage: InterfaceLanguageModel
    let updates: UpdatesModel
    let relaunch: () -> Void

    private var menuBarNote: LocalizedStringKey? {
        settings.settings.showsMenuBarIcon ? nil : "Open Waft again to get to Settings."
    }

    var body: some View {
        SettingsSection("App") {
            ToggleRow("Open at login", isOn: $settings.launchesAtLogin)
            RowDivider()
            ToggleRow("Show in menu bar", isOn: $settings.settings.showsMenuBarIcon, description: menuBarNote)
            RowDivider()
            InterfaceLanguageRow(model: interfaceLanguage)
        }
        .motion(Motion.layout, value: settings.settings.showsMenuBarIcon)

        SettingsSection("Permissions", subtitle: "Waft needs both to type for you.") {
            DividedForEach(Permission.allCases, id: \.self) { permission in
                PermissionRow(
                    permission: permission,
                    monitor: permissions,
                    description: .verbatim(permission.purpose),
                    relaunch: relaunch,
                )
            }
        }

        SettingsSection("Privacy") {
            ToggleRow(
                "Share anonymous usage data",
                isOn: $settings.sharesUsage,
                description: "How often you use each feature, never your words or audio.",
            )
            RowDivider()
            LinkRow(title: "What is sent", detail: "github.com/okoflow/waft", url: Self.usageDetails)
        }

        if updates.isAvailable {
            UpdatesSection(updates: updates)
        }
    }
}

private struct InterfaceLanguageRow: View {
    @Bindable var model: InterfaceLanguageModel

    private var current: String {
        guard let chosen = model.chosen else { return String(localized: "Same as macOS") }

        return InterfaceLanguageModel.name(of: chosen)
    }

    private var note: LocalizedStringKey? {
        model.needsRelaunch ? "Relaunch Waft to switch the language." : nil
    }

    var body: some View {
        SettingsRow("App language", description: note, labelsAccessory: true) {
            if model.needsRelaunch {
                Button("Relaunch", action: model.relaunch)
                    .transition(.opacity)
            }

            MenuPicker("App language", selection: $model.chosen, current: current) {
                Text("Same as macOS").tag(String?.none)
                Divider()

                ForEach(model.languages, id: \.self) { identifier in
                    Text(InterfaceLanguageModel.name(of: identifier)).tag(String?.some(identifier))
                }
            }
        }
        .motion(Motion.feedback, value: model.needsRelaunch)
    }
}

private struct UpdatesSection: View {
    @Bindable var updates: UpdatesModel

    var body: some View {
        SettingsSection("Updates") {
            ToggleRow("Check for updates automatically", isOn: $updates.checksAutomatically)
            RowDivider()

            SettingsRow(.verbatim(AppVersion.title)) {
                Button("Check Now", action: updates.check)
            }
        }
    }
}
