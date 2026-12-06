import SwiftUI

struct MenuBarHint: View {
    private static let barHeight: CGFloat = 28
    private static let markPadding: CGFloat = 6

    var body: some View {
        VStack(spacing: Metrics.inlineSpacing) {
            HStack(spacing: Metrics.controlSpacing) {
                Spacer()

                Image(nsImage: WaftMark.image)
                    .foregroundStyle(.white)
                    .padding(.horizontal, Self.markPadding)
                    .padding(.vertical, Metrics.labelSpacing)
                    .background(.white.opacity(0.25), in: .rect(cornerRadius: Metrics.inlineSpacing))

                Image(systemName: "wifi")
                    .foregroundStyle(.white.opacity(0.8))

                Image(systemName: "battery.75percent")
                    .foregroundStyle(.white.opacity(0.8))
            }
            .padding(.horizontal, Metrics.rowPadding)
            .frame(height: Self.barHeight)
            .background(.black.opacity(0.82), in: .rect(cornerRadius: Metrics.controlSpacing))

            HStack {
                Spacer()

                Text("Waft lives here")
                    .detailText()
            }
        }
        .accessibilityElement()
        .accessibilityLabel("Waft lives in the menu bar.")
    }
}
