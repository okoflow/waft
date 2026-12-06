import SwiftUI
import WaftCore

struct DictationSettingsPane: View {
    @Bindable var settings: SettingsModel

    let keyRecorder: KeyRecorder

    private var keyNote: LocalizedStringKey? {
        if let note = keyRecorder.note(for: .dictation) {
            return note
        }

        guard settings.settings.pushToTalkKey == .function else { return nil }

        return "Set “Press 🌐 key to” to Do Nothing in System Settings › Keyboard."
    }

    private var microphoneName: String {
        guard let microphone = settings.microphones.first(where: { $0.id == settings.settings.microphoneID }) else {
            return String(localized: "System default")
        }

        return microphone.name
    }

    var body: some View {
        DictationStartSection(settings: settings)

        SettingsSection("Recording") {
            SettingsRow("Dictation key", description: keyNote, labelsAccessory: true) {
                KeyRecorderField(
                    purpose: .dictation,
                    key: settings.settings.pushToTalkKey,
                    settings: settings.settings,
                    recorder: keyRecorder,
                ) { key in
                    settings.settings.pushToTalkKey = key
                }
            }

            RowDivider()

            PickerRow("Microphone", selection: $settings.settings.microphoneID, current: microphoneName) {
                Text("System default").tag(String?.none)

                ForEach(settings.microphones) { microphone in
                    Text(microphone.name).tag(String?.some(microphone.id))
                }
            }
        }
        .onAppear(perform: settings.refreshMicrophones)
        .onDisappear(perform: keyRecorder.stop)

        SettingsSection("Sounds") {
            ToggleRow(
                "Play sounds",
                isOn: $settings.settings.playsSounds,
                description: "A soft chime when recording starts and stops.",
            )
            RowDivider()
            ToggleRow(
                "Lower other sounds while recording",
                isOn: $settings.settings.lowersOtherSounds,
                description: "Turns the Mac's volume down to a quarter while you speak, then back up.",
            )
        }

        EditKeySection(settings: settings, keyRecorder: keyRecorder)
    }
}
