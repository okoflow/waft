import Testing
import WaftCore
@testable import WaftFeatures

struct SettingsModelTranslationTests {
    @Test(arguments: [
        (Language?.none, Language?.none, "Translate: Automatic → English"),
        (nil, .russian, "Translate: English ⇄ Russian"),
        (.russian, nil, "Translate: Russian → English"),
        (.russian, .russian, "Translate: Russian → English"),
    ])
    func `names the direction of translate in the menu`(source: Language?, twoWayLanguage: Language?, title: String) {
        let model = SettingsModel.inMemory()
        model.settings.languages = LanguageSelection.preferred(by: ["ru"])
        model.settings.translation = Translation(target: .english, twoWayLanguage: twoWayLanguage)
        model.translationSource = source

        #expect(model.translationTitle == title)
    }

    @Test
    func `offers every enabled language but the other side of the translation`() {
        let model = SettingsModel.inMemory()
        model.settings.languages = LanguageSelection.preferred(by: ["ko", "ru"])
        model.settings.translation = Translation(target: .german)
        model.translationSource = .russian

        #expect(model.translationSourceChoices == [.english, .korean, .russian])
        #expect(model.translationTargetChoices == [.german, .english, .korean])
    }
}
