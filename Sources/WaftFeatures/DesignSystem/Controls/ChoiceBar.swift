import SwiftUI

struct ChoiceBar<Value: Hashable, Accessory: View>: View {
    enum Surface {
        case inset
        case card
    }

    private let options: [Choice<Value>]
    private let selection: Value
    private let surface: Surface
    private let select: (Value) -> Void
    private let accessory: Accessory

    init(
        options: [Choice<Value>],
        selection: Value,
        surface: Surface = .inset,
        select: @escaping (Value) -> Void,
        @ViewBuilder accessory: () -> Accessory,
    ) {
        self.options = options
        self.selection = selection
        self.surface = surface
        self.select = select
        self.accessory = accessory()
    }

    var body: some View {
        let shape = RoundedRectangle(cornerRadius: Metrics.largeControlRadius, style: .continuous)

        HStack(alignment: .top, spacing: Metrics.choiceSpacing) {
            ChoiceFlow(spacing: Metrics.choiceSpacing) {
                ForEach(options, id: \.value) { option in
                    Button {
                        select(option.value)
                    } label: {
                        HStack(spacing: Metrics.labelSpacing) {
                            option.title

                            if option.needsWaftPlus {
                                ProBadge()
                            }
                        }
                    }
                    .buttonStyle(ChoiceButtonStyle(isSelected: option.value == selection))
                }
            }

            accessory
                .buttonStyle(ChoiceAccessoryButtonStyle())
        }
        .padding(Metrics.choiceSpacing)
        .background(surface == .card ? Palette.panelCard : Palette.control, in: shape)
        .overlay {
            if surface == .card {
                shape.strokeBorder(Palette.cardBorder, lineWidth: 1)
            }
        }
    }
}

extension ChoiceBar where Accessory == EmptyView {
    init(options: [Choice<Value>], selection: Value, surface: Surface = .inset, select: @escaping (Value) -> Void) {
        self.init(options: options, selection: selection, surface: surface, select: select) {
            EmptyView()
        }
    }
}
