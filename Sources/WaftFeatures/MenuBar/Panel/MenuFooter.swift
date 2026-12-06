import SwiftUI

struct MenuFooter: View {
    let model: AppModel

    private var hasMore: Bool {
        [model.pro.license == nil, model.updates.isAvailable].contains(true)
    }

    var body: some View {
        HStack(spacing: Metrics.controlSpacing) {
            Button(model.transcription.isLocked ? "Transcribe File (Waft+)…" : "Transcribe File…") {
                model.showTranscription()
            }

            Button(model.translator.isLocked ? "Translator (Waft+)…" : "Translator…") {
                model.showTranslator()
            }

            Spacer(minLength: 0)

            HStack(spacing: 0) {
                IconButton(symbolName: "gearshape", label: "Settings…") { model.showSettings() }
                    .keyboardShortcut(",")

                if hasMore {
                    Menu {
                        if model.pro.license == nil {
                            Button("Unlock Waft+…") { model.showSettings(.pro) }
                        }

                        if model.updates.isAvailable {
                            Button("Check for Updates…") { model.updates.check() }
                        }
                    } label: {
                        Image(systemName: "ellipsis.circle")
                            .font(.glyph)
                            .foregroundStyle(Palette.secondaryText)
                            .accessibilityHidden(true)
                    }
                    .menuStyle(.borderlessButton)
                    .menuIndicator(.hidden)
                    .frame(width: Metrics.controlHeight, height: Metrics.controlHeight)
                    .help(Text("More"))
                    .accessibilityLabel(Text("More"))
                }

                IconButton(symbolName: "power", label: "Quit Waft") { model.quit() }
                    .keyboardShortcut("q")
            }
        }
        .buttonStyle(PushButtonStyle())
    }
}
