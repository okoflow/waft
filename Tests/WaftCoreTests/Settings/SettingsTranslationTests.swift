import Testing
@testable import WaftCore

struct SettingsTranslationTests {
    @Test(arguments: [
        (Mode.clean, Language?.some(.english)),
        (.formal, .english),
        (.translate, nil),
    ])
    func `leaves the language pinned for the other modes out of translate`(mode: Mode, expected: Language?) {
        let settings = Settings(languages: LanguageSelection(languages: [.english, .russian], pinned: .english))

        #expect(settings.spokenLanguage(for: mode) == expected)
    }

    @Test(arguments: [
        (Language?.some(.russian), Language.english, Language?.some(.russian)),
        (nil, .english, nil),
        (.english, .english, nil),
        (.german, .english, nil),
    ])
    func `recognizes translate in the chosen source when it is enabled and differs from the target`(
        source: Language?,
        target: Language,
        expected: Language?,
    ) {
        var settings = Settings(languages: LanguageSelection(languages: [.english, .russian]))
        settings.translation = Translation(target: target)
        settings.translationSource = source

        #expect(settings.spokenLanguage(for: .translate) == expected)
    }

    @Test
    func `recognizes translate in the only enabled language`() {
        #expect(Settings(languages: LanguageSelection(languages: [.russian])).spokenLanguage(for: .translate) == .russian)
    }

    @Test
    func `drops the source when the target becomes the same language`() {
        var settings = Settings(languages: LanguageSelection(languages: [.english, .russian]))
        settings.translationSource = .russian

        settings.translate(into: .korean)

        #expect(settings.translationSource == .russian)

        settings.translate(into: .russian)

        #expect(settings.translationSource == nil)
        #expect(settings.translation.target == .russian)
    }

    @Test(arguments: [
        (Language.english, Language?.some(.english)),
        (.korean, nil),
    ])
    func `swaps the source and the target and detects a target that is not enabled`(
        target: Language,
        swappedSource: Language?,
    ) {
        var settings = Settings(languages: LanguageSelection(languages: [.english, .russian]))
        settings.translation = Translation(target: target)
        settings.translationSource = .russian

        settings.swapTranslationLanguages()

        #expect(settings.translation.target == .russian)
        #expect(settings.translationSource == swappedSource)
    }

    @Test
    func `swaps nothing while the source is detected`() {
        var settings = Settings(languages: LanguageSelection(languages: [.english, .russian]))

        settings.swapTranslationLanguages()

        #expect(!settings.canSwapTranslationLanguages)
        #expect(settings.translation.target == .english)
        #expect(settings.translationSource == nil)
    }
}
