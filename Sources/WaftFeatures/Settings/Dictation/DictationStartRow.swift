import SwiftUI
import WaftCore

struct DictationStartRow: View {
    let settings: SettingsModel

    private var options: [Choice<DictationStart>] {
        DictationStart.allCases.map { Choice(value: $0, title: Text($0.title)) }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: Metrics.inlineSpacing) {
            ChoiceBar(options: options, selection: settings.settings.dictationStart) { start in
                settings.settings.dictationStart = start
            }

            Text(settings.settings.dictationStart.detail)
                .detailText()
        }
        .settingsRowPadding()
    }
}
