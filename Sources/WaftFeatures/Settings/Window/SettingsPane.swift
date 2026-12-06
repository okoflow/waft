import Foundation

package enum SettingsPane: CaseIterable {
    case dictation
    case dictionary
    case modes
    case translation
    case history
    case general
    case pro

    var title: String {
        switch self {
        case .dictation: String(localized: "Dictation")
        case .dictionary: String(localized: "Dictionary")
        case .modes: String(localized: "Modes")
        case .translation: String(localized: "Translation")
        case .history: String(localized: "History")
        case .general: String(localized: "General")
        case .pro: String(localized: "Waft+")
        }
    }

    var needsWaftPlus: Bool {
        self == .translation
    }

    var symbolName: String {
        switch self {
        case .dictation: "mic.fill"
        case .dictionary: "book.closed.fill"
        case .modes: "slider.horizontal.3"
        case .translation: "character.bubble.fill"
        case .history: "clock.fill"
        case .general: "gearshape.fill"
        case .pro: "crown.fill"
        }
    }

    var tint: TileTint {
        switch self {
        case .dictation: .red
        case .dictionary: .orange
        case .modes: .teal
        case .translation: .blue
        case .history: .indigo
        case .general: .gray
        case .pro: .purple
        }
    }
}
