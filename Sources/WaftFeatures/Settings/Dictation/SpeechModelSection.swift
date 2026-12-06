import SwiftUI
import WaftCore

struct SpeechModelSection: View {
    let settings: SettingsModel
    let controller: SpeechModelController
    let pro: ProModel
    let state: SettingsWindowState

    private var options: [Choice<SpeechModel>] {
        SpeechModel.allCases.map { model in
            Choice(value: model, title: Text(verbatim: model.title), needsWaftPlus: model.needsWaftPlus)
        }
    }

    private var statusNote: LocalizedStringKey {
        guard let model = controller.lockedModelInUse else { return .verbatim(controller.chosenModel.summary) }

        return "\(model.title) is part of Waft+. Waft keeps using it until \(controller.chosenModel.title) is ready."
    }

    var body: some View {
        SettingsSection("Speech model", subtitle: "Whisper runs on this Mac, so audio never leaves it.") {
            ChoiceBar(options: options, selection: controller.chosenModel, select: choose)
                .settingsRowPadding()

            RowDivider()

            SettingsRow(.verbatim(controller.state.statusText), description: statusNote) {
                if let progress = controller.state.progress {
                    ProgressView(value: progress)
                        .frame(width: 100)
                }

                if controller.state.canRetry {
                    Button("Retry", action: controller.retry)
                }

                Button("Show in Finder", action: controller.revealInFinder)
            }
        }
    }

    private func choose(_ model: SpeechModel) {
        guard state.passesWaftPlusGate(isUnlocked: !pro.locks(model)) else { return }

        settings.settings.speechModel = model
    }
}
