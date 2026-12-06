extension Settings {
    package func pinnedLanguage(for mode: Mode) -> Language? {
        guard mode == .translate, languages.pinned == translation.target else { return languages.pinned }

        return nil
    }

    package func spokenLanguage(for mode: Mode) -> Language? {
        guard let pinned = pinnedLanguage(for: mode) else { return languages.onlyLanguage }

        return pinned
    }
}
