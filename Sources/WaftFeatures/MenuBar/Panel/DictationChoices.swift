import SwiftUI
import WaftCore

struct DictationChoices: View {
    let settings: SettingsModel
    let pro: ProModel
    let app: RunningApp?
    let showPro: () -> Void
    let chooseLanguages: () -> Void

    private var modeOptions: [Choice<Mode?>] {
        settings.settings.modes.map { mode in
            Choice(value: mode, title: Text(settings.settings.title(of: mode)), needsWaftPlus: pro.locks(mode))
        }
    }

    private var languageOptions: [Choice<Language?>] {
        let languages = settings.settings.languages.languages.map { language in
            Choice<Language?>(value: language, title: Text(language.displayName))
        }

        return [Choice(value: nil, title: Text("Automatic"))] + languages
    }

    private var targetOptions: [Choice<Language>] {
        let target = settings.settings.translation.target
        let languages = settings.settings.languages.languages
        let choices = languages.contains(target) ? languages : [target] + languages

        return choices.map { Choice(value: $0, title: Text($0.displayName)) }
    }

    private var appliedMode: Mode {
        settings.settings.mode(for: app?.bundleIdentifier)
    }

    var body: some View {
        ChoiceRow(Text("Mode"), options: modeOptions, selection: settings.settings.mode) { mode in
            guard let mode else { return }

            select(mode) { settings.settings.mode = mode }
        }

        ChoiceRow(Text("I speak"), options: languageOptions, selection: settings.pinnedLanguage) { language in
            settings.pinnedLanguage = language
        } accessory: {
            Button(action: chooseLanguages) {
                Text(Image(systemName: "plus"))
            }
            .help(Text("Choose Languages…"))
            .accessibilityLabel(Text("Choose Languages…"))
        }

        if appliedMode == .translate {
            ChoiceRow(Text("Translate into"), options: targetOptions, selection: settings.settings.translation.target) { target in
                settings.settings.translation.target = target
            }
        }

        if let app {
            ChoiceRow(
                Text("In \(app.name)"),
                options: [Choice(value: nil, title: Text("Default"))] + modeOptions,
                selection: settings.settings.appModes.mode(for: app.bundleIdentifier),
            ) { mode in
                select(mode) { settings.settings.appModes.set(mode, for: app.bundleIdentifier) }
            }
        }
    }

    private func select(_ mode: Mode?, apply: () -> Void) {
        if let mode, pro.locks(mode) {
            showPro()

            return
        }

        apply()
    }
}
