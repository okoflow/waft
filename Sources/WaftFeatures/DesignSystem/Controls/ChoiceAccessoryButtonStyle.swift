import SwiftUI

struct ChoiceAccessoryButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        let shape = RoundedRectangle(cornerRadius: Metrics.controlRadius, style: .continuous)

        configuration.label
            .font(.glyph)
            .foregroundStyle(Palette.secondaryText)
            .frame(width: Metrics.controlHeight, height: Metrics.controlHeight)
            .background(configuration.isPressed ? Palette.controlPressed : Palette.control, in: shape)
            .contentShape(shape)
    }
}
