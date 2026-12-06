import SwiftUI
import WaftCore

struct WelcomeStep: View {
    private static let groupsUnderDeviceControl = ProcessInfo.processInfo.isOperatingSystemAtLeast(
        OperatingSystemVersion(majorVersion: 27, minorVersion: 0, patchVersion: 0),
    )

    let model: AppModel

    private var message: LocalizedStringKey {
        let key = model.settings.settings.pushToTalkKey.title

        return switch model.settings.settings.dictationStart {
        case .hold, .holdOrDoubleTap: "Hold \(key), speak, and let go. The text appears at the cursor."
        case .tap: "Tap \(key), speak, and tap it again. The text appears at the cursor."
        }
    }

    private var speechModelStatus: String {
        let state = model.speechModelController.state
        guard state.isReady else { return state.statusText }

        return String(localized: "Speech model ready")
    }

    var body: some View {
        OnboardingStep(title: "Welcome to Waft", message: message) {
            AppIcon(size: Metrics.heroTileSize)
        } content: {
            VStack(spacing: Metrics.groupSpacing) {
                SettingsCard {
                    PermissionRow(
                        permission: .microphone,
                        monitor: model.permissions,
                        description: .verbatim(Permission.microphone.purpose),
                    )
                    RowDivider()
                    PermissionRow(
                        permission: .accessibility,
                        monitor: model.permissions,
                        description: .verbatim(Permission.accessibility.purpose),
                        relaunch: model.relaunch,
                    )
                }

                if Self.groupsUnderDeviceControl {
                    Text("On macOS 27, Accessibility is under Device Control and Data Access.")
                        .detailText()
                }

                HStack(spacing: Metrics.controlSpacing) {
                    Text(speechModelStatus)
                        .detailText()

                    if model.speechModelController.state.canRetry {
                        Button("Retry") { model.speechModelController.retry() }
                    }
                }
            }
        }
    }
}
