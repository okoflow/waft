import SwiftUI
import WaftCore

struct MenuPanel: View {
    let model: AppModel

    var body: some View {
        VStack(alignment: .leading, spacing: Metrics.panelSpacing) {
            MenuNotices(model: model)

            HStack(spacing: Metrics.controlSpacing) {
                Text(model.status.title(in: model.settings.settings))

                Spacer(minLength: 0)

                if let shortcutTitle = model.shortcuts.title(for: .modeCycle) {
                    Text("Next mode: \(shortcutTitle)")
                }
            }
            .detailText()

            DictationChoices(
                settings: model.settings,
                pro: model.pro,
                app: model.frontmostApp.app,
                showPro: { model.showSettings(.pro) },
                chooseLanguages: { model.showSettings(.speech) },
            )

            RecentDictations(
                history: model.history,
                copied: model.copiedRecent,
                canCopyLatest: model.queue.latestTranscript != nil,
                copyLatest: model.queue.copyLatestTranscript,
                showHistory: { model.showSettings(.history) },
            )

            MenuFooter(model: model)
        }
        .padding(Metrics.panelPadding)
        .frame(width: Metrics.panelWidth)
        .background(Palette.panel)
    }
}
