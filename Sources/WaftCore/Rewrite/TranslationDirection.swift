package struct TranslationDirection: Equatable, Sendable {
    package let source: Language
    package let target: Language

    package init(source: Language, target: Language) {
        self.source = source
        self.target = target
    }
}
