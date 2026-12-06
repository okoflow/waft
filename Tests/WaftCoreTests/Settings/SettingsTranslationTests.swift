import Testing
@testable import WaftCore

struct SettingsTranslationTests {
    @Test(arguments: [
        (Mode.clean, Language.english, Language?.some(.english)),
        (.translate, .korean, .english),
        (.translate, .english, nil),
    ])
    func `recognizes the spoken language unless translate goes into it`(
        mode: Mode,
        target: Language,
        expected: Language?,
    ) {
        var settings = Settings(languages: LanguageSelection(languages: [.english, .russian], pinned: .english))
        settings.translation = Translation(target: target)

        #expect(settings.spokenLanguage(for: mode) == expected)
        #expect(settings.pinnedLanguage(for: mode) == expected)
    }

    @Test
    func `recognizes translate in the only enabled language`() {
        #expect(Settings(languages: LanguageSelection(languages: [.russian])).spokenLanguage(for: .translate) == .russian)
    }
}
