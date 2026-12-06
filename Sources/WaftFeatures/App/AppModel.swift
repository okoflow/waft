package import Foundation
import WaftCore

package final class AppModel {
    private static let modeSample = String(localized: "um so I think we should uh meet on Friday")
    private static let translatorSample = String(localized: "hey can u send me the report by friday? thanks")

    let settings: SettingsModel
    let permissions: PermissionMonitor
    let speechModelController: SpeechModelController
    let history: HistoryModel
    let statistics: StatisticsModel
    let vocabulary: VocabularyModel
    let apiKeys: PerProvider<APIKeyModel>
    let localModels: LocalModelsModel
    let frontmostApp: FrontmostAppTracker
    let keyRecorder = KeyRecorder()
    let shortcuts: GlobalShortcutController
    let shortcutRecorder: ShortcutRecorder
    let onboarding: OnboardingModel
    let transcription: FileTranscriptionModel
    let pro: ProModel
    let updates: UpdatesModel
    let interfaceLanguage: InterfaceLanguageModel
    let queue: DictationQueue
    let modeTryout: TryoutModel
    let translator: TranslatorModel
    let translatorTryout: TryoutModel
    let copiedRecent = CopyFeedback<Date>()

    private let usage: UsageReporter
    private let modeSwitcher: ModeSwitcher
    private let translatorShortcuts: TranslatorShortcuts
    private let hud: HUDController
    private let keyMonitor: KeyMonitorController
    private let dictation: DictationController
    private let inserter: any TextInserter
    private let lifecycle: any AppLifecycle
    private let windows = WindowPresenter()

    var status: AppStatus {
        AppStatus.current(
            isRecording: dictation.isRecording,
            permissionsGranted: permissions.allGranted,
            keyMonitor: keyMonitor.status,
            speechModel: speechModelController.state,
        )
    }

    var needsSetup: Bool {
        AppStatus.needsSetup(hasCompletedSetup: settings.settings.hasCompletedSetup, permissionsGranted: permissions.allGranted)
    }

    package init(dependencies: AppDependencies) {
        settings = Self.makeSettings(dependencies)
        permissions = PermissionMonitor(provider: dependencies.permissions)
        pro = Self.makePro(dependencies)
        speechModelController = Self.makeSpeechModelController(dependencies, settings: settings, pro: pro)
        hud = HUDController(copy: dependencies.clipboard.copy)
        shortcuts = GlobalShortcutController(shortcuts: dependencies.shortcuts, settings: settings)
        shortcutRecorder = ShortcutRecorder(settings: settings, shortcuts: shortcuts)
        statistics = StatisticsModel(store: dependencies.statisticsStore)
        usage = Self.makeUsage(dependencies, settings: settings, pro: pro)
        history = HistoryModel(store: dependencies.historyStore, settings: settings, clipboard: dependencies.clipboard)
        vocabulary = Self.makeVocabulary(dependencies)
        queue = Self.makeQueue(dependencies, history: history, statistics: statistics, hud: hud)
        modeTryout = Self.makeTryout(dependencies, settings: settings, pro: pro, defaultSample: Self.modeSample)
        keyMonitor = KeyMonitorController(monitor: dependencies.keyEventMonitor)
        dictation = DictationController(
            keyEventMonitor: dependencies.keyEventMonitor,
            recordings: Self.makeRecordings(dependencies, settings: settings, hud: hud),
            settings: settings,
            permissions: permissions,
            speechModelController: speechModelController,
            vocabulary: vocabulary,
            keyRecorder: keyRecorder,
            shortcutRecorder: shortcutRecorder,
            pro: pro,
            queue: queue,
        )
        modeSwitcher = ModeSwitcher(shortcuts: shortcuts, settings: settings, hud: hud, pro: pro)
        apiKeys = Self.makeAPIKeys(dependencies)
        localModels = LocalModelsModel(browser: dependencies.localServers, settings: settings)
        frontmostApp = FrontmostAppTracker(monitor: dependencies.frontmostAppMonitor)
        translator = Self.makeTranslator(dependencies, settings: settings, pro: pro)
        translatorTryout = Self.makeTryout(dependencies, settings: settings, pro: pro, defaultSample: Self.translatorSample)
        translatorShortcuts = Self.makeTranslatorShortcuts(dependencies, shortcuts, settings: settings, pro: pro, hud: hud)
        onboarding = OnboardingModel(permissions: permissions, settings: settings)
        transcription = Self.makeTranscription(dependencies, controller: speechModelController, settings: settings, pro: pro)
        updates = UpdatesModel(updater: dependencies.updater)
        interfaceLanguage = InterfaceLanguageModel(store: dependencies.interfaceLanguageStore, lifecycle: dependencies.lifecycle)
        inserter = dependencies.inserter
        lifecycle = dependencies.lifecycle

        connectModels()
    }

    package func start() {
        permissions.startMonitoring()
        speechModelController.start()
        keyMonitor.start()
        dictation.start()
        modeSwitcher.start()
        translatorShortcuts.start()
        frontmostApp.start()
        updates.start()
        history.expireOldEntries()
        usage.start()
        hud.prepareWindow()

        if [needsSetup, settings.settings.usageSharing == .undecided].contains(true) {
            showSetup()
        }
    }

    package func prepareToQuit() async {
        await dictation.prepareToQuit()
        await queue.waitUntilIdle()
        await inserter.waitUntilIdle()
    }

    package func open(_ url: URL) {
        guard let key = ActivationLink.key(in: url) else { return }

        pro.draft = key
        pro.activateDraft()

        showSettings(.pro)
    }

    package func showSettings(_ pane: SettingsPane? = nil) {
        windows.showSettings(pane, for: self)
    }

    func showSetup() {
        if settings.settings.hasCompletedSetup {
            onboarding.resume()
        }

        windows.showOnboarding(for: self)
    }

    func showTranscription() {
        windows.showTranscription(for: self)
    }

    func showTranslator() {
        windows.showTranslator(for: self)
    }

    func relaunch() {
        lifecycle.relaunch()
    }

    func quit() {
        lifecycle.quit()
    }

    private func connectModels() {
        settings.onLanguagesChange = { [weak speechModelController] in speechModelController?.reload() }
        settings.onSpeechModelChange = { [weak speechModelController] in speechModelController?.modelDidChange() }
        pro.onAccessChange = { [weak speechModelController] in speechModelController?.modelDidChange() }
        settings.onHistoryLimitsChange = { [weak history] in history?.keepWithinLimits() }
        settings.onShortcutsChange = { [weak shortcuts] in shortcuts?.settingsDidChange() }
        permissions.onChange = { [weak self] in self?.permissionsDidChange() }
        speechModelController.onReady = { [weak self] in self?.speechModelDidBecomeReady() }
        onboarding.onFinish = { [weak self] in self?.finishOnboarding() }
        updates.onShowingUpdateChange = { [weak self] in self?.windows.updateActivationPolicy() }
        translatorShortcuts.onOpenTranslator = { [weak self] in self?.showTranslator() }
        connectUsage()
        connectWindows()
    }

    private func connectUsage() {
        let record: (UsageEvent) -> Void = { [weak usage] in usage?.record($0) }

        settings.onUsageSharingChange = { [weak usage] in usage?.start() }
        queue.onUsage = record
        translator.onUsage = record
        translatorShortcuts.onUsage = record
        transcription.onUsage = record
    }

    private func connectWindows() {
        windows.onOnboardingClose = { [weak onboarding] in onboarding?.reset() }

        windows.onSettingsClose = { [weak keyRecorder, weak shortcutRecorder] in
            keyRecorder?.stop()
            shortcutRecorder?.stop()
        }

        windows.onTranscriptionClose = { [weak transcription] in transcription?.cancel() }
        windows.onTranslatorClose = { [weak translator] in translator?.stop() }
        windows.isShowingUpdate = { [weak updates] in updates?.isShowingUpdate == true }
        windows.dictationTakesEscape = { [weak dictation] time in dictation?.takesEscape(pressedAt: time) == true }
    }

    private func permissionsDidChange() {
        keyMonitor.permissionsDidChange()
        onboarding.permissionsDidChange()
    }

    private func speechModelDidBecomeReady() {
        hud.show(HUDMessage(kind: .information, title: AppStatus.readyMessage(in: settings.settings)))
    }

    private func finishOnboarding() {
        settings.settings.hasCompletedSetup = true

        windows.closeOnboarding()
    }
}
