import SwiftUI
import WaftCore

struct DictationChoices: View {
    let settings: SettingsModel
    let pro: ProModel
    let app: RunningApp?
    let showPro: () -> Void
    let chooseLanguages: () -> Void

    private var modeOptions: [Choice<Mode>] {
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
            AppModeRow(app: app, settings: settings, pro: pro) { mode in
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

private struct AppModeRow: View {
    let app: RunningApp
    let settings: SettingsModel
    let pro: ProModel
    let select: (Mode?) -> Void

    private var ownMode: Mode? {
        settings.settings.appModes.mode(for: app.bundleIdentifier)
    }

    private var defaultTitle: String {
        String(localized: "Default (\(settings.settings.title(of: settings.settings.mode)))")
    }

    private var current: String {
        guard let ownMode else { return defaultTitle }

        return settings.settings.title(of: ownMode)
    }

    private var selection: Binding<Mode?> {
        Binding(
            get: { ownMode },
            set: { mode in select(mode) },
        )
    }

    var body: some View {
        let shape = RoundedRectangle(cornerRadius: Metrics.largeControlRadius, style: .continuous)

        HStack(spacing: Metrics.controlSpacing) {
            Text("In \(app.name)")
                .font(.control)

            Spacer(minLength: 0)

            MenuPicker("In \(app.name)", selection: selection, current: current) {
                Text(defaultTitle).tag(Mode?.none)

                ForEach(settings.settings.modes, id: \.self) { mode in
                    pro.optionTitle(of: mode, in: settings.settings).tag(Mode?.some(mode))
                }
            }
        }
        .padding(.horizontal, Metrics.rowPadding)
        .frame(minHeight: Metrics.largeControlHeight)
        .background(Palette.panelCard, in: shape)
        .overlay {
            shape.strokeBorder(Palette.cardBorder, lineWidth: 1)
        }
    }
}
