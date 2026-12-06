extension Settings {
    package var chosenTranslationSource: Language? {
        guard let translationSource,
              translationSource != translation.target,
              languages.languages.contains(translationSource) else {
            return nil
        }

        return translationSource
    }

    package var canSwapTranslationLanguages: Bool {
        chosenTranslationSource != nil
    }

    package func spokenLanguage(for mode: Mode) -> Language? {
        guard mode == .translate else { return languages.forcedLanguage }
        guard let chosenTranslationSource else { return languages.onlyLanguage }

        return chosenTranslationSource
    }

    package mutating func translate(into target: Language) {
        translation.target = target

        guard translationSource == target else { return }

        translationSource = nil
    }

    package mutating func swapTranslationLanguages() {
        guard let source = chosenTranslationSource else { return }

        let target = translation.target

        translation.target = source
        translationSource = languages.languages.contains(target) ? target : nil
    }
}
