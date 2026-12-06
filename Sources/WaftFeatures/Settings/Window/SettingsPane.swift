import Foundation

package enum SettingsPane: CaseIterable {
    case guide
    case dictation
    case speech
    case dictionary
    case modes
    case aiModel
    case translation
    case history
    case general
    case pro

    var title: String {
        switch self {
        case .guide: String(localized: "Guide")
        case .dictation: String(localized: "Dictation")
        case .speech: String(localized: "Speech")
        case .dictionary: String(localized: "Dictionary")
        case .modes: String(localized: "Modes")
        case .aiModel: String(localized: "AI Model")
        case .translation: String(localized: "Translation")
        case .history: String(localized: "History")
        case .general: String(localized: "General")
        case .pro: String(localized: "Waft+")
        }
    }

    var summary: String {
        switch self {
        case .guide: String(localized: "Where everything is")
        case .dictation: String(localized: "The key, how to start, the microphone, and sounds")
        case .speech: String(localized: "The languages you speak and the speech model")
        case .dictionary: String(localized: "Names, words, and snippets")
        case .modes: String(localized: "Built-in modes, your modes, and a mode for each app")
        case .aiModel: String(localized: "Claude, OpenAI, or a local server, the key, and the instructions")
        case .translation: String(localized: "Which languages to translate into, and the translator's shortcuts")
        case .history: String(localized: "Your dictations and statistics")
        case .general: String(localized: "Login, the menu bar, permissions, and updates")
        case .pro: String(localized: "The trial, the license, and what Waft+ adds")
        }
    }

    var needsWaftPlus: Bool {
        self == .translation || self == .aiModel
    }

    var symbolName: String {
        switch self {
        case .guide: "map.fill"
        case .dictation: "mic.fill"
        case .speech: "waveform"
        case .dictionary: "book.closed.fill"
        case .modes: "slider.horizontal.3"
        case .aiModel: "cpu.fill"
        case .translation: "character.bubble.fill"
        case .history: "clock.fill"
        case .general: "gearshape.fill"
        case .pro: "crown.fill"
        }
    }

    var tint: TileTint {
        switch self {
        case .guide: .purple
        case .dictation: .red
        case .speech: .green
        case .dictionary: .orange
        case .modes: .teal
        case .aiModel: .indigo
        case .translation: .blue
        case .history: .indigo
        case .general: .gray
        case .pro: .purple
        }
    }
}
