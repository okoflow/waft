import SwiftUI
import WaftCore

struct TranslatorModelSection: View {
    @Bindable var settings: SettingsModel

    var body: some View {
        switch settings.settings.modelProvider {
        case .localServer:
            SettingsSection("Translator") {
                SettingsRow("Model", description: "The local server's model, chosen above.") {
                    if settings.settings.localServer.isConfigured {
                        Text(verbatim: settings.settings.localServer.model)
                            .font(.rowTitle)
                            .foregroundStyle(Palette.secondaryText)
                    }
                }
            }

        case let .cloud(provider):
            SettingsSection("Translator", subtitle: "The translator can use its own model.") {
                CloudModelRow(model: $settings.settings.translator.cloudModel, provider: provider)
            }
        }
    }
}
