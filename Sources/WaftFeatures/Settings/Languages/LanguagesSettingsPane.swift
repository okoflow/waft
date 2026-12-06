import Foundation
import SwiftUI
import WaftCore

struct LanguagesSettingsPane: View {
    @Bindable var settings: SettingsModel

    private var selection: LanguageSelection {
        settings.settings.languages
    }

    private var spokenLanguageOptions: [Choice<Language?>] {
        let languages = selection.languages.map { Choice(value: Optional($0), title: Text(verbatim: $0.displayName)) }

        return [Choice(value: nil, title: Text("Automatic"))] + languages
    }

    private var spokenLanguageNote: LocalizedStringKey? {
        let alike = Language.soundAlike(among: selection.languages)
        guard !alike.isEmpty else { return nil }

        let names = Language.inlineList(alike)

        let note = String(localized: "\(names) sound alike. If Waft mixes them up, choose one as the spoken language.")

        return .verbatim(note.sentenceCased())
    }

    private var suggestedLanguages: [Language] {
        selection.suggestions(from: Locale.preferredLanguages)
    }

    private var addableLanguages: [Language] {
        Language.allByDisplayName.filter { !selection.languages.contains($0) }
    }

    var body: some View {
        SettingsSection("Languages", subtitle: "Waft listens for these languages.") {
            ForEach(selection.languages, id: \.self) { language in
                LanguageRow(language: language, settings: settings, canRemove: selection.languages.count > 1) {
                    settings.settings.languages = selection.removing(language)
                }
                .rowTransition()

                RowDivider()
                    .rowTransition()
            }

            VStack(alignment: .leading, spacing: Metrics.inlineSpacing) {
                Text("Spoken language")
                    .font(.rowTitle)

                ChoiceBar(options: spokenLanguageOptions, selection: settings.pinnedLanguage) { language in
                    settings.pinnedLanguage = language
                }

                if let spokenLanguageNote {
                    Text(spokenLanguageNote)
                        .detailText()
                }
            }
            .settingsRowPadding()
        } footer: {
            Menu {
                if !suggestedLanguages.isEmpty {
                    Section("Suggested") {
                        ForEach(suggestedLanguages, id: \.self) { language in
                            AddLanguageButton(language: language, settings: settings)
                        }
                    }
                }

                Section("All Languages") {
                    ForEach(addableLanguages, id: \.self) { language in
                        AddLanguageButton(language: language, settings: settings)
                    }
                }
            } label: {
                Text("Add Language")
            }
            .menuStyle(.button)
            .menuIndicator(.hidden)
            .fixedSize()
            .disabled(addableLanguages.isEmpty)
        }
        .motion(Motion.layout, value: selection.languages)
    }
}

private struct AddLanguageButton: View {
    let language: Language
    let settings: SettingsModel

    private var title: String {
        guard language.displayName != language.nativeName else { return language.displayName }

        return "\(language.displayName) · \(language.nativeName)"
    }

    var body: some View {
        Button(title) {
            settings.settings.languages = settings.settings.languages.adding(language)
        }
    }
}

private struct LanguageRow: View {
    let language: Language
    let settings: SettingsModel
    let canRemove: Bool
    let remove: () -> Void

    private var description: LocalizedStringKey? {
        guard language.nativeName != language.displayName else { return nil }

        return .verbatim(language.displayName)
    }

    var body: some View {
        SettingsRow(.verbatim(language.nativeName), description: description) {
            if let chosen = settings.settings.writingVariants.variant(for: language) {
                MenuPicker("Writing system", selection: variantBinding(showing: chosen), current: chosen.nativeName) {
                    ForEach(language.writingVariants, id: \.self) { variant in
                        Text(verbatim: variant.nativeName).tag(variant)
                    }
                }
            }

            RemoveButton(help: "Remove \(language.displayName)", action: remove)
                .disabled(!canRemove)
        }
    }

    private func variantBinding(showing chosen: WritingVariant) -> Binding<WritingVariant> {
        Binding(
            get: { chosen },
            set: { settings.settings.writingVariants = settings.settings.writingVariants.choosing($0, for: language) },
        )
    }
}
