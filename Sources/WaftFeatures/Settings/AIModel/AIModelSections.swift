import SwiftUI
import WaftCore

struct AIModelSections: View {
    @Bindable var settings: SettingsModel

    let apiKeys: PerProvider<APIKeyModel>
    let localModels: LocalModelsModel

    private var providerOptions: [Choice<ModelProvider>] {
        let clouds = CloudProvider.allCases.map { Choice(value: ModelProvider.cloud($0), title: Text(verbatim: $0.title)) }

        return clouds + [Choice(value: .localServer, title: Text(verbatim: ModelProvider.localServer.title))]
    }

    var body: some View {
        SettingsSection(
            "AI model",
            subtitle: "AI modes, editing by voice, and the translator use this model.",
        ) {
            ChoiceBar(options: providerOptions, selection: settings.settings.modelProvider) { provider in
                settings.settings.modelProvider = provider
            }
            .settingsRowPadding()
        }
        .motion(Motion.layout, value: settings.settings.modelProvider)

        switch settings.settings.modelProvider {
        case .localServer:
            LocalServerSection(settings: settings, localModels: localModels)
        case let .cloud(provider):
            CloudProviderSection(settings: settings, provider: provider, apiKey: apiKeys[provider])
        }
    }
}
