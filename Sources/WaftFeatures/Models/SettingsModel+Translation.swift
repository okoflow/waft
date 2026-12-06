import Foundation
import WaftCore

extension SettingsModel {
    var translationTarget: Language {
        get { settings.translation.target }
        set { settings.translation.target = newValue }
    }

    var translationTargetChoices: [Language] {
        let target = settings.translation.target

        return [target] + settings.languages.languages.filter { $0 != target }
    }

    func spokenLanguageChoices(for mode: Mode) -> [Language] {
        guard mode == .translate else { return settings.languages.languages }

        return settings.languages.languages.filter { $0 != settings.translation.target }
    }

    func dictationTitle(for mode: Mode) -> String {
        let modeTitle = settings.title(of: mode)
        let spoken = spokenLanguageTitle(for: mode)
        guard mode == .translate else { return String(localized: "\(modeTitle) · \(spoken)") }

        let target = settings.translation.target.displayName
        if settings.pinnedLanguage(for: mode) == nil, let twoWayLanguage = settings.translation.twoWayLanguage {
            return String(localized: "\(modeTitle) · \(target) ⇄ \(twoWayLanguage.displayName)")
        }

        return String(localized: "\(modeTitle) · \(spoken) → \(target)")
    }

    private func spokenLanguageTitle(for mode: Mode) -> String {
        guard let pinned = settings.pinnedLanguage(for: mode) else { return String(localized: "Automatic") }

        return pinned.displayName
    }
}
