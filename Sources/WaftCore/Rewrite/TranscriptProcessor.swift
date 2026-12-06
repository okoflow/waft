package struct TranscriptProcessor: Sendable {
    private let rewriters: Rewriters

    package init(rewriters: Rewriters) {
        self.rewriters = rewriters
    }

    private static func kind(
        for mode: Mode,
        language: Language,
        translation: TranslationDirection?,
        vocabulary: [String],
        setup: RewriteSetup,
    ) -> RewriteRequest.Kind {
        switch mode {
        case .custom:
            .custom(instructions: setup.instructions, language: language, vocabulary: vocabulary)

        case .raw, .light, .clean, .formal, .translate:
            .cleanup(
                instructions: setup.instructions,
                language: spokenLanguage(language, translation: translation),
                target: translation?.target,
                vocabulary: vocabulary,
            )
        }
    }

    private static func spokenLanguage(_ recognized: Language, translation: TranslationDirection?) -> Language {
        guard let translation else { return recognized }

        return translation.source
    }

    private static func writingVariant(
        of transcript: Transcript,
        after processed: ProcessedText,
        translation: TranslationDirection?,
        setup: RewriteSetup,
    ) -> WritingVariant? {
        switch processed.mode {
        case .custom:
            nil

        case .translate:
            translation.flatMap { setup.writingVariants.variant(for: $0.target) }

        case .raw, .light, .clean, .formal:
            transcript.variant
        }
    }

    package func process(
        _ transcript: Transcript,
        mode: Mode,
        setup: RewriteSetup,
        vocabulary: Vocabulary,
        allowsAI: Bool,
    ) async -> ProcessedText {
        let language = transcript.language

        let corrected = vocabulary.correcting(transcript.text, language: language)

        if let snippet = vocabulary.snippet(matchingWhole: corrected, language: language) {
            return ProcessedText(text: snippet, mode: .raw)
        }

        let translation = mode == .translate ? setup.translation.direction(forSpoken: language, text: corrected) : nil

        let kind = allowsAI
            ? Self.kind(for: mode, language: language, translation: translation, vocabulary: vocabulary.promptTerms, setup: setup)
            : nil

        let processed = await apply(mode, to: corrected, language: language, rewriting: kind, setup: setup)

        let variant = Self.writingVariant(of: transcript, after: processed, translation: translation, setup: setup)

        let written = processed.text.written(in: variant, keeping: vocabulary.promptTerms)

        let recorrected = vocabulary.correcting(written, language: language)

        let finished = vocabulary.expandingSnippets(in: recorrected, language: language)

        return ProcessedText(
            text: finished,
            mode: processed.mode,
            fallback: processed.fallback,
            translation: processed.mode == .translate ? translation : nil,
        )
    }

    package func edit(
        _ selection: String,
        following instruction: Transcript,
        setup: RewriteSetup,
    ) async throws(RewriteError) -> String {
        let edited = try await rewrite(
            instruction.text,
            as: .edit(selection: selection, language: instruction.language),
            setup: setup,
            deadline: setup.editDeadline,
        )

        return edited.withOuterWhitespace(of: selection)
    }

    package func rework(_ text: String, as task: TextTask, setup: RewriteSetup) async throws(RewriteError) -> String {
        let kind = RewriteRequest.Kind.text(task, instructions: setup.instructions)

        let reworked = try await rewrite(text, as: kind, setup: setup, deadline: setup.editDeadline)
            .withOuterWhitespace(of: text)

        guard case let .translate(_, target) = task else { return reworked }

        return reworked.written(in: setup.writingVariants.variant(for: target), keeping: [])
    }

    private func apply(
        _ mode: Mode,
        to text: String,
        language: Language,
        rewriting kind: RewriteRequest.Kind?,
        setup: RewriteSetup,
    ) async -> ProcessedText {
        switch mode {
        case .raw:
            return ProcessedText(text: text, mode: .raw)

        case .light:
            return ProcessedText(text: light(text, language: language), mode: .light)

        case .clean, .formal, .translate, .custom:
            let lightened = light(text, language: language)
            guard !lightened.isBlank else { return ProcessedText(text: lightened, mode: .light) }
            guard let kind else { return ProcessedText(text: lightened, mode: .light, fallback: .needsWaftPlus) }

            do throws(RewriteError) {
                let rewritten = try await rewrite(text, as: kind, setup: setup, deadline: setup.deadline)

                return ProcessedText(text: rewritten, mode: mode)
            } catch {
                return ProcessedText(text: lightened, mode: .light, fallback: RewriteFallback(error))
            }
        }
    }

    private func light(_ text: String, language: Language) -> String {
        VoiceCommands.apply(LightModeRules.apply(text, language: language), language: language)
    }

    private func rewrite(
        _ text: String,
        as kind: RewriteRequest.Kind,
        setup: RewriteSetup,
        deadline: Duration,
    ) async throws(RewriteError) -> String {
        let request = RewriteRequest(
            text: text,
            kind: kind,
            localServer: setup.localServerInUse,
            cloudModel: setup.cloudModelInUse,
            deadline: deadline,
        )

        let rewriter = rewriters[setup.provider]

        let answer = try await RewriteDeadline.run(request.deadline) { () async throws(RewriteError) -> String in
            try await rewriter.rewrite(request)
        }

        return try RewriteValidator.validated(answer, for: request)
    }
}
