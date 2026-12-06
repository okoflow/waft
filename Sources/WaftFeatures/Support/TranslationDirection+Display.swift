import WaftCore

extension TranslationDirection {
    var title: String {
        "\(source.displayName) → \(target.displayName)"
    }
}
