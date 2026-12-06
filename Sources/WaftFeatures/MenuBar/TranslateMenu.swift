import SwiftUI
import WaftCore

struct TranslateMenu: View {
    let settings: SettingsModel
    let chooseLanguages: () -> Void

    var body: some View {
        Menu(settings.translationTitle) {
            Section("From") {
                Picker("From", selection: Bindable(settings).translationSource) {
                    Text("Automatic").tag(Language?.none)

                    ForEach(settings.translationSourceChoices, id: \.self) { language in
                        Text(language.displayName).tag(Language?.some(language))
                    }
                }
                .pickerStyle(.inline)
                .labelsHidden()
            }

            Section("Into") {
                Picker("Into", selection: Bindable(settings).translationTarget) {
                    ForEach(settings.translationTargetChoices, id: \.self) { language in
                        Text(language.displayName).tag(language)
                    }
                }
                .pickerStyle(.inline)
                .labelsHidden()
            }

            Divider()

            Button("Swap Languages") { settings.settings.swapTranslationLanguages() }
                .disabled(!settings.settings.canSwapTranslationLanguages)

            Button("More Languages…", action: chooseLanguages)
        }
    }
}
