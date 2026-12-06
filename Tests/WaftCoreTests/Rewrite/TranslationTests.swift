import Foundation
import Testing
@testable import WaftCore

struct TranslationTests {
    @Test(arguments: [(Language.english, Language.russian), (.german, .english), (.russian, .english)])
    func `translates into the target unless the target language was spoken`(spoken: Language, expected: Language) {
        let translation = Translation(target: .english, twoWayLanguage: .russian)

        #expect(translation.target(forSpoken: spoken) == expected)
    }

    @Test(arguments: [Language.german, .english])
    func `translates one way without a second language`(spoken: Language) {
        #expect(Translation(target: .german).target(forSpoken: spoken) == .german)
    }

    @Test(arguments: [
        (Language.english, "привет, как дела", Language.russian, Language.english),
        (.russian, "see you soon", .english, .russian),
        (.english, "see you soon", .english, .russian),
        (.russian, "12:30", .russian, .english),
    ])
    func `takes a two-way direction from the script of the text when the speech model guessed wrong`(
        spoken: Language,
        text: String,
        source: Language,
        target: Language,
    ) {
        let translation = Translation(target: .english, twoWayLanguage: .russian)

        #expect(translation.direction(forSpoken: spoken, text: text) == TranslationDirection(source: source, target: target))
    }

    @Test(arguments: [(Language.english, Language.german), (.german, .english)])
    func `keeps the recognized language when both languages share a script`(spoken: Language, target: Language) {
        let translation = Translation(target: .english, twoWayLanguage: .german)

        #expect(translation.direction(forSpoken: spoken, text: "bis morgen") == TranslationDirection(
            source: spoken,
            target: target,
        ))
    }

    @Test
    func `translates a third language into the target whatever its script`() {
        let translation = Translation(target: .english, twoWayLanguage: .russian)

        #expect(translation.direction(forSpoken: .serbian, text: "vidimo se") == TranslationDirection(
            source: .serbian,
            target: .english,
        ))
    }

    @Test
    func `ignores the script of the text without a second language`() {
        let translation = Translation(target: .english)

        #expect(translation.direction(forSpoken: .russian, text: "see you") == TranslationDirection(
            source: .russian,
            target: .english,
        ))
    }

    @Test
    func `drops a second language equal to the target`() {
        let translation = Translation(target: .french, twoWayLanguage: .french)

        #expect(translation.twoWayLanguage == nil)
        #expect(translation.target(forSpoken: .french) == .french)
    }

    @Test
    func `drops the second language when either side changes to match the other`() {
        var translation = Translation(target: .english, twoWayLanguage: .russian)
        translation.target = .russian

        #expect(translation.twoWayLanguage == nil)

        translation.twoWayLanguage = .russian

        #expect(translation.twoWayLanguage == nil)

        translation.twoWayLanguage = .german

        #expect(translation.twoWayLanguage == .german)
    }

    @Test(arguments: [
        (#"{}"#, Translation()),
        (#"{"target":"de","twoWayLanguage":"uk"}"#, Translation(target: .german, twoWayLanguage: .ukrainian)),
        (#"{"target":"de","twoWayLanguage":"de"}"#, Translation(target: .german)),
        (#"{"target":"xx","twoWayLanguage":"ru"}"#, Translation(target: .english, twoWayLanguage: .russian)),
        (#"{"target":"ja","twoWayLanguage":42}"#, Translation(target: .japanese)),
    ])
    func `decodes leniently`(json: String, expected: Translation) throws {
        #expect(try JSONDecoder().decode(Translation.self, from: Data(json.utf8)) == expected)
    }
}
