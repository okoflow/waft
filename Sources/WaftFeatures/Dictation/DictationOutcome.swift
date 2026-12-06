import Foundation
import WaftCore

enum DictationOutcome {
    case delivered(TextDelivery.Outcome, ProcessedText)
    case noSpeech
    case failed(String)
    case partFailed
    case editFailed(String)

    private static func detail(of processed: ProcessedText, requested mode: Mode, provider: ModelProvider) -> String? {
        guard let fallback = processed.fallback else { return nil }
        guard mode == .translate else { return fallback.message(for: provider) }

        return fallback.translationMessage(for: provider)
    }

    func message(for provider: ModelProvider, requested mode: Mode) -> HUDMessage {
        switch self {
        case let .delivered(delivery, processed):
            delivery.message(
                showing: processed.text,
                detail: Self.detail(of: processed, requested: mode, provider: provider),
                caption: processed.translation?.title,
            )

        case .noSpeech:
            HUDMessage(kind: .information, title: String(localized: "Didn't catch that"))

        case let .failed(reason):
            HUDMessage(kind: .warning, title: String(localized: "Transcription failed"), detail: reason)

        case .partFailed:
            .missingPart

        case let .editFailed(reason):
            HUDMessage(kind: .warning, title: String(localized: "Couldn't edit the text"), detail: reason)
        }
    }
}
