import SwiftUI

struct SettingsCard<Content: View>: View {
    private let fill: Color
    private let content: Content

    init(fill: Color = Palette.card, @ViewBuilder content: () -> Content) {
        self.fill = fill
        self.content = content()
    }

    var body: some View {
        let shape = RoundedRectangle.card

        VStack(alignment: .leading, spacing: 0) {
            content
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(fill, in: shape)
        .clipShape(shape)
        .overlay {
            shape.strokeBorder(Palette.cardBorder, lineWidth: 1)
        }
    }
}
