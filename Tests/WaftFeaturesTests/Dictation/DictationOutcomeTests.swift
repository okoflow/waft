import Testing
import WaftCore
@testable import WaftFeatures

struct DictationOutcomeTests {
    private nonisolated static let fallback = RewriteFallback.timeout.message(for: .cloud(.claude))

    @Test(arguments: [
        (DictationOutcome.noSpeech, HUDMessage.Kind.information, "Didn't catch that", String?.none),
        (.failed("The model crashed."), .warning, "Transcription failed", "The model crashed."),
        (.partFailed, .warning, "Part of the dictation is missing", "Choose Retry Last Dictation in the menu bar panel."),
        (.editFailed("You're offline"), .warning, "Couldn't edit the text", "You're offline"),
    ])
    func `maps each failure to its HUD message`(
        outcome: DictationOutcome,
        kind: HUDMessage.Kind,
        title: String,
        detail: String?,
    ) {
        #expect(outcome.message(for: .cloud(.claude), requested: .clean) == HUDMessage(kind: kind, title: title, detail: detail))
    }

    @Test(arguments: [
        (TextDelivery.Outcome.pasted, RewriteFallback?.none, HUDMessage.Kind.pasted, String?.none),
        (.pasted, .timeout, .pasted, fallback),
        (.copied, nil, .copied, nil),
        (.copied, .timeout, .copied, fallback),
        (.keptOutOfPasswordField, nil, .copied, "Not pasted into a password field"),
        (.keptOutOfPasswordField, .timeout, .copied, "Not pasted into a password field"),
    ])
    func `shows the delivered text with its detail`(
        delivery: TextDelivery.Outcome,
        reason: RewriteFallback?,
        kind: HUDMessage.Kind,
        detail: String?,
    ) {
        let outcome = DictationOutcome.delivered(delivery, ProcessedText(text: "Hi.", mode: .light, fallback: reason))

        #expect(outcome.message(for: .cloud(.claude), requested: .clean) == HUDMessage(kind: kind, title: "Hi.", detail: detail))
    }

    @Test
    func `names the direction of a translation`() {
        let direction = TranslationDirection(source: .russian, target: .english)
        let outcome = DictationOutcome.delivered(.pasted, ProcessedText(text: "Hi.", mode: .translate, translation: direction))

        let message = outcome.message(for: .cloud(.claude), requested: .translate)

        #expect(message == HUDMessage(kind: .pasted, title: "Hi.", caption: direction.title))
    }

    @Test
    func `says a translation that fell back was not translated`() {
        let outcome = DictationOutcome.delivered(.pasted, ProcessedText(text: "Привет.", mode: .light, fallback: .timeout))

        let message = outcome.message(for: .cloud(.claude), requested: .translate)

        #expect(message.detail == RewriteFallback.timeout.translationMessage(for: .cloud(.claude)))
        #expect(message.caption == nil)
    }
}
