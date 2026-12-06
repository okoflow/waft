import SwiftUI

struct ChoiceRow<Value: Hashable, Accessory: View>: View {
    private let title: Text
    private let options: [Choice<Value>]
    private let selection: Value
    private let select: (Value) -> Void
    private let accessory: Accessory

    init(
        _ title: Text,
        options: [Choice<Value>],
        selection: Value,
        select: @escaping (Value) -> Void,
        @ViewBuilder accessory: () -> Accessory,
    ) {
        self.title = title
        self.options = options
        self.selection = selection
        self.select = select
        self.accessory = accessory()
    }

    var body: some View {
        VStack(alignment: .leading, spacing: Metrics.inlineSpacing) {
            title
                .font(.panelHeading)
                .foregroundStyle(Palette.secondaryText)
                .textCase(.uppercase)
                .accessibilityAddTraits(.isHeader)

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

                accessory
                    .buttonStyle(ChoiceButtonStyle(isSelected: false))
            }
            .padding(Metrics.choiceSpacing)
            .background(Palette.control, in: RoundedRectangle(cornerRadius: Metrics.largeControlRadius, style: .continuous))
        }
    }
}

extension ChoiceRow where Accessory == EmptyView {
    init(_ title: Text, options: [Choice<Value>], selection: Value, select: @escaping (Value) -> Void) {
        self.init(title, options: options, selection: selection, select: select) {
            EmptyView()
        }
    }
}
