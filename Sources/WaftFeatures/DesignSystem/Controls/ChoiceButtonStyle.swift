import SwiftUI

struct ChoiceButtonStyle: ButtonStyle {
    let isSelected: Bool

    func makeBody(configuration: Configuration) -> some View {
        let shape = RoundedRectangle(cornerRadius: Metrics.controlRadius, style: .continuous)

        configuration.label
            .font(.control)
            .lineLimit(1)
            .foregroundStyle(.primary)
            .padding(.horizontal, Metrics.choicePadding)
            .frame(maxWidth: .infinity, minHeight: Metrics.controlHeight)
            .background {
                if isSelected {
                    shape
                        .fill(Palette.choice)
                        .shadow(color: .black.opacity(0.12), radius: 1, y: 1)
                } else if configuration.isPressed {
                    shape.fill(Palette.controlPressed)
                }
            }
            .contentShape(shape)
            .motion(Motion.fade, value: isSelected)
            .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}
