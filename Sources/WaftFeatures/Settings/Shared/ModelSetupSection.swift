import SwiftUI
import WaftCore

struct ModelSetupSection<Content: View>: View {
    private let title: LocalizedStringKey
    private let subtitle: LocalizedStringKey?
    private let setupNote: LocalizedStringKey?
    private let state: SettingsWindowState
    private let content: Content

    init(
        _ title: LocalizedStringKey,
        setup: AIModelSetup,
        settings: SettingsModel,
        apiKeys: PerProvider<APIKeyModel>,
        pro: ProModel,
        state: SettingsWindowState,
        subtitle: LocalizedStringKey? = nil,
        @ViewBuilder content: () -> Content,
    ) {
        self.title = title
        self.subtitle = subtitle
        setupNote = setup.missingSetup(in: settings, apiKeys: apiKeys, pro: pro)
        self.state = state
        self.content = content()
    }

    var body: some View {
        if let setupNote {
            SettingsSection(title, subtitle: subtitle) {
                content
            } footer: {
                Text(setupNote)
                    .detailText()

                if state.selection != .modes {
                    Button("Set Up…") { state.selection = .modes }
                }
            }
        } else {
            SettingsSection(title, subtitle: subtitle) {
                content
            }
        }
    }
}
