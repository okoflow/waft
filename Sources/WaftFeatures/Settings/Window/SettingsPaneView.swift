import SwiftUI

struct SettingsPaneView: View {
    let model: AppModel
    let state: SettingsWindowState

    var body: some View {
        switch (state.editedMode, state.editedTextTask) {
        case let (mode?, _):
            ModeEditorPage(mode: mode, settings: model.settings, tryout: model.modeTryout, state: state)

        case let (nil, kind?):
            TextTaskEditorPage(kind: kind, settings: model.settings, tryout: model.translatorTryout, state: state)

        case (nil, nil):
            SettingsPage(.verbatim(state.selection.title), needsWaftPlus: state.selection.needsWaftPlus) {
                content
            }
            .id(state.selection)
        }
    }

    @ViewBuilder
    private var content: some View {
        switch state.selection {
        case .guide:
            GuideSettingsPane(state: state)

        case .dictation:
            DictationSettingsPane(settings: model.settings, keyRecorder: model.keyRecorder)

        case .speech:
            LanguagesSection(settings: model.settings)

            SpeechModelSection(settings: model.settings, controller: model.speechModelController, pro: model.pro, state: state)

        case .dictionary:
            DictionarySettingsPane(vocabulary: model.vocabulary)

        case .modes:
            ModesSettingsPane(
                settings: model.settings,
                apiKeys: model.apiKeys,
                shortcuts: model.shortcuts,
                shortcutRecorder: model.shortcutRecorder,
                pro: model.pro,
                state: state,
            )

        case .aiModel:
            AIModelSettingsPane(model: model, state: state)

        case .translation:
            TranslationSettingsPane(
                settings: model.settings,
                apiKeys: model.apiKeys,
                shortcuts: model.shortcuts,
                shortcutRecorder: model.shortcutRecorder,
                pro: model.pro,
                state: state,
            ) {
                model.showTranslator()
            }

        case .history:
            StatisticsSections(statistics: model.statistics)

            HistorySettingsPane(settings: model.settings, history: model.history, state: state)

        case .general:
            GeneralSettingsPane(
                settings: model.settings,
                permissions: model.permissions,
                interfaceLanguage: model.interfaceLanguage,
                updates: model.updates,
                relaunch: model.relaunch,
            )

            AboutSection()

        case .pro:
            ProSettingsPane(pro: model.pro)
        }
    }
}
