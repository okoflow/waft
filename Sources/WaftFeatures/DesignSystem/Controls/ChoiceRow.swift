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

            ChoiceBar(options: options, selection: selection, surface: .card, select: select) {
                accessory
            }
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
