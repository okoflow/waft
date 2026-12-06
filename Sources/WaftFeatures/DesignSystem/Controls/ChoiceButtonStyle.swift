import SwiftUI

struct ChoiceButtonStyle: ButtonStyle {
    let isSelected: Bool

    func makeBody(configuration: Configuration) -> some View {
        let shape = RoundedRectangle(cornerRadius: Metrics.controlRadius, style: .continuous)

        configuration.label
            .font(isSelected ? .selectedControl : .control)
            .lineLimit(1)
            .foregroundStyle(isSelected ? Color.white : Color.primary)
            .padding(.horizontal, Metrics.choicePadding)
            .frame(maxWidth: .infinity, minHeight: Metrics.controlHeight)
            .background {
                if isSelected {
                    shape.fill(Palette.accentFill.opacity(configuration.isPressed ? Palette.pressedOpacity : 1))
                } else if configuration.isPressed {
                    shape.fill(Palette.controlPressed)
                }
            }
            .contentShape(shape)
            .motion(Motion.fade, value: isSelected)
            .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}
