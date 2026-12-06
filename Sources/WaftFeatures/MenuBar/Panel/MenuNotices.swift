import SwiftUI
import WaftCore

struct MenuNotices: View {
    let model: AppModel

    var body: some View {
        if model.needsSetup {
            MenuNotice("Finish Setup…", action: model.showSetup)
        }

        if model.speechModelController.state.canRetry {
            MenuNotice("Retry Speech Model") { model.speechModelController.retry() }
        }

        if model.queue.canRetry {
            MenuNotice("Retry Last Dictation", action: model.queue.retryFailedDictation)
        }

        if model.updates.hasPendingUpdate {
            MenuNotice("Install Update…") { model.updates.check() }
        }
    }
}

private struct MenuNotice: View {
    let title: LocalizedStringKey
    let action: () -> Void

    init(_ title: LocalizedStringKey, action: @escaping () -> Void) {
        self.title = title
        self.action = action
    }

    var body: some View {
        let shape = RoundedRectangle(cornerRadius: Metrics.largeControlRadius, style: .continuous)

        Button(action: action) {
            HStack(spacing: Metrics.controlSpacing) {
                Image(systemName: "exclamationmark.circle.fill")
                    .foregroundStyle(Palette.warning)
                    .accessibilityHidden(true)

                Text(title)
                    .font(.prominentControl)

                Spacer(minLength: 0)
            }
            .padding(.horizontal, Metrics.controlPadding)
            .frame(minHeight: Metrics.largeControlHeight)
            .background(Palette.warning.opacity(0.12), in: shape)
            .contentShape(shape)
        }
        .buttonStyle(.plain)
    }
}
