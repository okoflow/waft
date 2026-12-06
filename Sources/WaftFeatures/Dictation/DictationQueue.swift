import Foundation
import Observation
import os
import WaftCore

@Observable
final class DictationQueue {
    private static let idleTimeout = Duration.seconds(60)
    private static let retryLifetime = Duration.seconds(600)

    static var transcribingLabel: String {
        String(localized: "Transcribing…")
    }

    private static var editingLabel: String {
        String(localized: "Editing…")
    }

    @ObservationIgnored var onUsage: ((UsageEvent) -> Void)?

    private(set) var latestTranscript: String?

    private var failedJob: DictationJob?

    @ObservationIgnored private var pendingCount = 0
    @ObservationIgnored private var transcriptExpiry: Task<Void, Never>?
    @ObservationIgnored private var failedJobExpiry: Task<Void, Never>?

    private let transcriber: any Transcriber
    private let processor: TranscriptProcessor
    private let delivery: TextDelivery
    private let clipboard: any Clipboard
    private let history: HistoryModel
    private let statistics: StatisticsModel
    private let hud: HUDController
    private let transcriptLifetime: Duration
    private let continuation: AsyncStream<DictationJob>.Continuation

    var canRetry: Bool {
        failedJob != nil
    }

    init(
        transcriber: any Transcriber,
        rewriters: Rewriters,
        inserter: any TextInserter,
        clipboard: any Clipboard,
        history: HistoryModel,
        statistics: StatisticsModel,
        hud: HUDController,
        transcriptLifetime: Duration = .seconds(600),
    ) {
        self.transcriber = transcriber
        processor = TranscriptProcessor(rewriters: rewriters)
        delivery = TextDelivery(inserter: inserter, clipboard: clipboard)
        self.clipboard = clipboard
        self.history = history
        self.statistics = statistics
        self.hud = hud
        self.transcriptLifetime = transcriptLifetime

        let (jobs, continuation) = AsyncStream.makeStream(of: DictationJob.self)
        self.continuation = continuation

        Task { [weak self] in
            for await job in jobs {
                await self?.run(job)
            }
        }
    }

    private static func workingLabel(for job: DictationJob, transcript: Transcript) -> String {
        guard job.mode == .translate else { return String(localized: "Cleaning up…") }

        let direction = job.setup.translation.direction(forSpoken: transcript.language, text: transcript.text)

        return String(localized: "Translating \(direction.title)…")
    }

    private static func describe(_ fallback: RewriteFallback?) -> String {
        guard let fallback else { return "none" }

        return fallback.rawValue
    }

    func submit(_ job: DictationJob) {
        pendingCount += 1

        hud.setWorking(Self.transcribingLabel)

        continuation.yield(job)
    }

    func copyLatestTranscript() {
        guard let latestTranscript else { return }

        clipboard.copy(latestTranscript)
    }

    func waitUntilIdle() async {
        await Poll.until(timeout: Self.idleTimeout) { pendingCount == 0 }
    }

    private func run(_ job: DictationJob) async {
        let outcome = await outcome(of: job)

        pendingCount -= 1

        hud.setWorking(pendingCount > 0 ? Self.transcribingLabel : nil)
        hud.show(outcome.message(for: job.setup.provider, requested: job.mode))
    }

    private func outcome(of job: DictationJob) async -> DictationOutcome {
        let transcript: Transcript?

        do {
            transcript = try await transcriber.transcribe(
                job.samples,
                in: job.language,
                writing: job.variants,
                vocabulary: job.vocabulary.promptTerms,
            )
        } catch {
            Logger.dictation.error("Transcription failed: \(error.logDescription, privacy: .public)")

            keepForRetry(job)

            return .failed(error.localizedDescription)
        }

        guard let transcript else {
            Logger.dictation.info("No speech in the recording")

            return .noSpeech
        }

        let outcome = await outcome(of: transcript, for: job)
        let recordedJob = record(outcome, transcribed: transcript.text, for: job)

        guard transcript.isIncomplete else { return outcome }

        keepForRetry(recordedJob)

        return reportingMissingPart(before: outcome)
    }

    private func outcome(of transcript: Transcript, for job: DictationJob) async -> DictationOutcome {
        if let selection = job.selection {
            return await edit(selection, following: transcript, for: job)
        }

        if job.mode.usesAI, job.allowsAI {
            hud.setWorking(Self.workingLabel(for: job, transcript: transcript))
        }

        let processed = await processor.process(
            transcript,
            mode: job.mode,
            setup: job.setup,
            vocabulary: job.vocabulary,
            allowsAI: job.allowsAI,
        )

        log(transcript, processed, for: job)

        return await deliver(processed, for: job)
    }

    private func edit(_ selection: String, following transcript: Transcript, for job: DictationJob) async -> DictationOutcome {
        hud.setWorking(Self.editingLabel)

        do throws(RewriteError) {
            let edited = try await processor.edit(selection, following: transcript, setup: job.setup)

            return await deliver(ProcessedText(text: edited, mode: job.mode), for: job)
        } catch {
            return .editFailed(error.explanation(for: job.setup.provider))
        }
    }

    private func deliver(_ processed: ProcessedText, for job: DictationJob) async -> DictationOutcome {
        guard !processed.text.isEmpty else { return .noSpeech }

        rememberLatest(processed.text)

        let outcome = await pasteOrCopy(processed.text, for: job)

        return .delivered(outcome, processed)
    }

    private func pasteOrCopy(_ text: String, for job: DictationJob) async -> TextDelivery.Outcome {
        guard job.pastes else { return delivery.copy(text) }

        return await delivery.deliver(text, into: job.target, releasing: job.key)
    }

    private func rememberLatest(_ text: String) {
        latestTranscript = text

        transcriptExpiry?.cancel()

        transcriptExpiry = Task { [weak self, transcriptLifetime] in
            guard await Task.slept(for: transcriptLifetime), !Task.isCancelled else { return }

            self?.latestTranscript = nil
        }
    }

    private func log(_ transcript: Transcript, _ processed: ProcessedText, for job: DictationJob) {
        Logger.dictation.notice(
            """
            Recognized \(transcript.text.count) characters of \(transcript.language.rawValue, privacy: .public) \
            from \(SpeechAudio.duration(of: job.samples), format: .fixed(precision: 1)) s of audio \
            in \(transcript.duration, privacy: .public); \
            mode \(job.mode.rawValue, privacy: .public) ran as \(processed.mode.rawValue, privacy: .public), \
            fallback \(Self.describe(processed.fallback), privacy: .public); \
            processed \(processed.text.count) characters
            """,
        )
    }
}

extension DictationQueue {
    func retryFailedDictation() {
        guard let failedJob else { return }

        forgetFailedJob()
        submit(failedJob.copyingInsteadOfPasting())
    }

    private func keepForRetry(_ job: DictationJob) {
        failedJob = job

        failedJobExpiry?.cancel()

        failedJobExpiry = Task { [weak self] in
            guard await Task.slept(for: Self.retryLifetime), !Task.isCancelled else { return }

            self?.failedJob = nil
        }
    }

    private func reportingMissingPart(before outcome: DictationOutcome) -> DictationOutcome {
        guard case .noSpeech = outcome else {
            hud.show(.missingPart)

            return outcome
        }

        return .partFailed
    }

    private func forgetFailedJob() {
        failedJob = nil

        failedJobExpiry?.cancel()
    }
}

extension DictationQueue {
    private func record(_ outcome: DictationOutcome, transcribed transcript: String, for job: DictationJob) -> DictationJob {
        guard case let .delivered(delivery, processed) = outcome else { return job }
        guard delivery != .keptOutOfPasswordField, !job.isForPasswordField else { return job.forPasswordField() }
        guard job.selection == nil else {
            onUsage?(.voiceEdit)

            return job
        }

        let counted = statistics.record(processed.text, seconds: SpeechAudio.duration(of: job.samples), replacing: job.record)

        let entry = DictationHistory.Entry(
            date: counted.date,
            text: processed.text,
            mode: processed.mode,
            app: job.target.bundleIdentifier,
            transcript: transcript,
        )

        guard job.record == nil else {
            history.replace(entry)

            return job.recorded(as: counted)
        }

        history.add(entry)
        onUsage?(.dictation(processed.mode))

        return job.recorded(as: counted)
    }
}
