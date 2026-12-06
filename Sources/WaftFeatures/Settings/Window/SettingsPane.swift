import Foundation

package enum SettingsPane: CaseIterable {
    case dictation
    case languages
    case speechModel
    case dictionary
    case modes
    case apps
    case aiModel
    case translation
    case history
    case general
    case pro

    var title: String {
        switch self {
        case .dictation: String(localized: "Dictation")
        case .languages: String(localized: "Languages")
        case .speechModel: String(localized: "Speech Model")
        case .dictionary: String(localized: "Dictionary")
        case .modes: String(localized: "Modes")
        case .apps: String(localized: "Apps")
        case .aiModel: String(localized: "AI Model")
        case .translation: String(localized: "Translation")
        case .history: String(localized: "History")
        case .general: String(localized: "General")
        case .pro: String(localized: "Waft+")
        }
    }

    var needsWaftPlus: Bool {
        self == .translation || self == .aiModel
    }

    var symbolName: String {
        switch self {
        case .dictation: "mic.fill"
        case .languages: "globe"
        case .speechModel: "waveform"
        case .dictionary: "book.closed.fill"
        case .modes: "slider.horizontal.3"
        case .apps: "square.grid.2x2.fill"
        case .aiModel: "cpu.fill"
        case .translation: "character.bubble.fill"
        case .history: "clock.fill"
        case .general: "gearshape.fill"
        case .pro: "crown.fill"
        }
    }

    var tint: TileTint {
        switch self {
        case .dictation: .red
        case .languages: .green
        case .speechModel: .purple
        case .dictionary: .orange
        case .modes: .teal
        case .apps: .blue
        case .aiModel: .indigo
        case .translation: .blue
        case .history: .indigo
        case .general: .gray
        case .pro: .purple
        }
    }
}
