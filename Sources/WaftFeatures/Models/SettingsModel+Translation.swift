import Foundation
import WaftCore

extension SettingsModel {
    var translationSource: Language? {
        get { settings.chosenTranslationSource }
        set { settings.translationSource = newValue }
    }

    var translationTarget: Language {
        get { settings.translation.target }
        set { settings.translate(into: newValue) }
    }

    var translationSourceChoices: [Language] {
        settings.languages.languages.filter { $0 != settings.translation.target }
    }

    var translationTargetChoices: [Language] {
        let target = settings.translation.target
        let enabled = settings.languages.languages.filter { $0 != target && $0 != settings.chosenTranslationSource }

        return [target] + enabled
    }

    var translationTitle: String {
        let target = settings.translation.target.displayName

        if let source = settings.chosenTranslationSource {
            return String(localized: "Translate: \(source.displayName) → \(target)")
        }

        if let twoWayLanguage = settings.translation.twoWayLanguage {
            return String(localized: "Translate: \(target) ⇄ \(twoWayLanguage.displayName)")
        }

        return String(localized: "Translate: \(String(localized: "Automatic")) → \(target)")
    }
}
