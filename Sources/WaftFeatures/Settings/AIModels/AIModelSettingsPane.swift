import SwiftUI

struct AIModelSettingsPane: View {
    let model: AppModel
    let state: SettingsWindowState

    var body: some View {
        if !model.pro.isUnlocked {
            ProGateBanner.aiModes { state.selection = .pro }
        }

        AIModelSections(settings: model.settings, apiKeys: model.apiKeys, localModels: model.localModels)

        TranslatorModelSection(settings: model.settings)

        TranslatorInstructionsSection(settings: model.settings, pro: model.pro, state: state)
    }
}
