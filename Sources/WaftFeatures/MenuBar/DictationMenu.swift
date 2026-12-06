import SwiftUI
import WaftCore

struct DictationMenu: View {
    let settings: SettingsModel
    let pro: ProModel
    let app: RunningApp?
    let shortcutTitle: String?
    let showPro: () -> Void
    let chooseLanguages: () -> Void

    private var mode: Mode {
        settings.settings.mode(for: app?.bundleIdentifier)
    }

    private var defaultMode: Binding<Mode> {
        Binding(
            get: { settings.settings.mode },
            set: { mode in
                guard !pro.locks(mode) else {
                    showPro()

                    return
                }

                settings.settings.mode = mode
            },
        )
    }

    private var spokenLanguage: Binding<Language?> {
        Binding(
            get: { settings.settings.pinnedLanguage(for: mode) },
            set: { settings.pinnedLanguage = $0 },
        )
    }

    var body: some View {
        Menu(settings.dictationTitle(for: mode)) {
            Section("Mode") {
                Picker("Mode", selection: defaultMode) {
                    ForEach(settings.settings.modes, id: \.self) { mode in
                        pro.optionTitle(of: mode, in: settings.settings).tag(mode)
                    }
                }
                .pickerStyle(.inline)
                .labelsHidden()

                if let app {
                    AppModeMenu(app: app, settings: settings, pro: pro, showPro: showPro)
                }

                if let shortcutTitle {
                    Text("Next mode: \(shortcutTitle)")
                }
            }

            Section("I speak") {
                Picker("I speak", selection: spokenLanguage) {
                    Text("Automatic").tag(Language?.none)

                    ForEach(settings.spokenLanguageChoices(for: mode), id: \.self) { language in
                        Text(language.displayName).tag(Language?.some(language))
                    }
                }
                .pickerStyle(.inline)
                .labelsHidden()
            }

            if mode == .translate {
                Section("Translate into") {
                    Picker("Translate into", selection: Bindable(settings).translationTarget) {
                        ForEach(settings.translationTargetChoices, id: \.self) { language in
                            Text(language.displayName).tag(language)
                        }
                    }
                    .pickerStyle(.inline)
                    .labelsHidden()
                }
            }

            Divider()

            Button("Choose Languages…", action: chooseLanguages)
        }
    }
}
