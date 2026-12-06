import Testing
import WaftCore
@testable import WaftFeatures

struct SettingsModelTranslationTests {
    @Test(arguments: [
        (Mode.light, Language?.none, Language?.none, "Light · Automatic"),
        (.light, .russian, nil, "Light · Russian"),
        (.translate, nil, nil, "Translate · Automatic → English"),
        (.translate, nil, .russian, "Translate · English ⇄ Russian"),
        (.translate, .russian, .russian, "Translate · Russian → English"),
        (.translate, .english, nil, "Translate · Automatic → English"),
    ])
    func `names the mode and the languages of dictation in the menu`(
        mode: Mode,
        pinned: Language?,
        twoWayLanguage: Language?,
        title: String,
    ) {
        let model = SettingsModel.inMemory()
        model.settings.languages = LanguageSelection.preferred(by: ["ru"]).pinning(pinned)
        model.settings.translation = Translation(target: .english, twoWayLanguage: twoWayLanguage)

        #expect(model.dictationTitle(for: mode) == title)
    }

    @Test
    func `offers every enabled language but the target as the spoken one in translate`() {
        let model = SettingsModel.inMemory()
        model.settings.languages = LanguageSelection.preferred(by: ["ko", "ru"])
        model.settings.translation = Translation(target: .german)

        #expect(model.spokenLanguageChoices(for: .clean) == [.english, .korean, .russian])
        #expect(model.translationTargetChoices == [.german, .english, .korean, .russian])

        model.translationTarget = .korean

        #expect(model.spokenLanguageChoices(for: .translate) == [.english, .russian])
    }
}
