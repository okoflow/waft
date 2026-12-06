import Testing
@testable import WaftCore

struct TranscriptProcessorTranslationTests {
    @Test
    func `translates a two-way dictation by its script when the speech model named the wrong language`() async throws {
        let log = RewriteLog()
        let setup = RewriteSetup.fixture(
            provider: .cloud(.claude),
            instructions: "Translate.",
            translation: Translation(target: .english, twoWayLanguage: .russian),
        )

        let processed = await TranscriptProcessor.answering(.success("See you tomorrow."), log: log)
            .process(.spoken("увидимся завтра", in: .english), mode: .translate, setup: setup, vocabulary: .empty, allowsAI: true)

        let message = try RewritePrompt.userMessage(for: #require(await log.requests.first))

        #expect(processed.translation == TranslationDirection(source: .russian, target: .english))
        #expect(message.hasPrefix("Spoken language: Russian.\nTranslate into: American English."))
    }

    @Test
    func `names no direction when a translation falls back to light`() async {
        let setup = RewriteSetup.fixture(
            provider: .cloud(.claude),
            instructions: "Translate.",
            translation: Translation(target: .german),
        )

        let processed = await TranscriptProcessor.answering(.failure(.timeout), log: RewriteLog())
            .process(.spoken("see you tomorrow"), mode: .translate, setup: setup, vocabulary: .empty, allowsAI: true)

        #expect(processed.mode == .light)
        #expect(processed.translation == nil)
    }
}
