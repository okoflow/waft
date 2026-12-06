import Foundation
import WaftCore

extension SettingsModel {
    var pinnedLanguage: Language? {
        get { settings.languages.pinned }
        set { settings.languages = settings.languages.pinning(newValue) }
    }
}
