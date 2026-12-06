import SwiftUI
import WaftCore

struct MenuContent: View {
    let model: AppModel

    private var translatorShortcut: KeyboardShortcut? {
        guard let combination = model.shortcuts.combination(for: .translator) else { return nil }

        return combination.keyboardShortcut(in: model.shortcuts.layout)
    }

    var body: some View {
        Text(model.status.title(in: model.settings.settings))

        if model.needsSetup {
            Button("Finish Setup…", action: model.showSetup)
        }

        if model.speechModelController.state.canRetry {
            Button("Retry Speech Model") { model.speechModelController.retry() }
        }

        if model.updates.hasPendingUpdate {
            Button("Install Update…") { model.updates.check() }
        }

        Divider()

        DictationMenu(
            settings: model.settings,
            pro: model.pro,
            app: model.frontmostApp.app,
            shortcutTitle: model.shortcuts.title(for: .modeCycle),
            showPro: { model.showSettings(.pro) },
            chooseLanguages: { model.showSettings(.dictation) },
        )

        Divider()

        if model.queue.canRetry {
            Button("Retry Last Dictation", action: model.queue.retryFailedDictation)
        }

        RecentMenu(history: model.history, queue: model.queue) { model.showSettings(.history) }

        Button(model.translator.isLocked ? "Translator (Waft+)…" : "Translator…") {
            model.showTranslator()
        }
        .keyboardShortcut(translatorShortcut)

        Button(model.transcription.isLocked ? "Transcribe File (Waft+)…" : "Transcribe File…") {
            model.showTranscription()
        }

        Divider()

        Button("Settings…") { model.showSettings() }
            .keyboardShortcut(",")

        if model.pro.license == nil {
            Button("Unlock Waft+…") { model.showSettings(.pro) }
        }

        if model.updates.isAvailable {
            Button("Check for Updates…") { model.updates.check() }
        }

        Divider()

        Button("Quit Waft") { model.quit() }
            .keyboardShortcut("q")
    }
}
