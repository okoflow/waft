package struct Translation: Codable, Equatable, Sendable {
    package var target: Language {
        didSet { dropTwoWayLanguageEqualToTarget() }
    }

    package var twoWayLanguage: Language? {
        didSet { dropTwoWayLanguageEqualToTarget() }
    }

    package init(target: Language = .english, twoWayLanguage: Language? = nil) {
        self.target = target
        self.twoWayLanguage = twoWayLanguage == target ? nil : twoWayLanguage
    }

    package init(from decoder: any Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)

        self.init(target: container.decode(.target, default: .english), twoWayLanguage: container.decodeIfValid(.twoWayLanguage))
    }

    package func direction(forSpoken spoken: Language, text: String) -> TranslationDirection {
        let fromSpeech = TranslationDirection(source: spoken, target: target(forSpoken: spoken))
        guard let twoWayLanguage,
              [target, twoWayLanguage].contains(spoken),
              let script = WritingScript.dominant(in: text) else {
            return fromSpeech
        }

        let writtenLikeTarget = target.scripts.contains(script)
        guard writtenLikeTarget != twoWayLanguage.scripts.contains(script) else { return fromSpeech }
        guard writtenLikeTarget else { return TranslationDirection(source: twoWayLanguage, target: target) }

        return TranslationDirection(source: target, target: twoWayLanguage)
    }

    func target(forSpoken spoken: Language) -> Language {
        guard spoken == target, let twoWayLanguage else { return target }

        return twoWayLanguage
    }

    private mutating func dropTwoWayLanguageEqualToTarget() {
        guard twoWayLanguage == target else { return }

        twoWayLanguage = nil
    }
}
