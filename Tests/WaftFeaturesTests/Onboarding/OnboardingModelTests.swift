import Testing
import WaftCore
@testable import WaftFeatures

struct OnboardingModelTests {
    enum Navigation: CaseIterable {
        case reset
        case resume
        case advance
        case finish
    }

    @Test
    func `waits on the welcome step until both permissions are granted`() {
        let onboarding = model(FakePermissionProvider([.accessibility: .granted]))

        #expect(!onboarding.canProceed)

        onboarding.proceed()

        #expect(onboarding.step == .welcome)
    }

    @Test
    func `goes from the welcome step to the practice and back`() {
        let onboarding = model(FakePermissionProvider([.microphone: .granted, .accessibility: .granted]))

        onboarding.proceed()

        #expect(onboarding.step == .practice)

        onboarding.goBack()

        #expect(onboarding.step == .welcome)
        #expect(!onboarding.canGoBack)
    }

    @Test
    func `moves on once both permissions are granted`() async {
        let setup = OnboardingSetup(.microphone, grantedPause: .zero)

        setup.setStatus(.granted, for: .microphone)
        setup.model.permissionsDidChange()

        #expect(await Poll.until(timeout: .seconds(5)) { setup.model.step == .practice })
    }

    @Test
    func `stays on the welcome step while a permission is missing`() {
        let setup = OnboardingSetup(.microphone)

        setup.setStatus(.denied, for: .accessibility)
        setup.setStatus(.granted, for: .microphone)
        setup.model.permissionsDidChange()

        #expect(setup.model.advanceTask == nil)
        #expect(setup.model.step == .welcome)
    }

    @Test
    func `asks to add Accessibility again when macOS ignores the switch and moves on once it counts`() async {
        let setup = OnboardingSetup(.accessibility, grantedPause: .zero)

        setup.permissions.appDidBecomeActive()

        #expect(!setup.permissions.needsAccessibilityReAdded)

        await setup.permissions.request(.accessibility)
        setup.permissions.appDidBecomeActive()

        #expect(setup.permissions.needsAccessibilityReAdded)
        #expect(setup.model.step == .welcome)

        setup.setStatus(.granted, for: .accessibility)
        setup.model.permissionsDidChange()

        #expect(!setup.permissions.needsAccessibilityReAdded)
        #expect(await Poll.until(timeout: .seconds(5)) { setup.model.step == .practice })
    }

    @Test
    func `finishes on the done step`() {
        var finishCount = 0
        let onboarding = model(FakePermissionProvider([.microphone: .granted, .accessibility: .granted]))
        onboarding.onFinish = { finishCount += 1 }

        for _ in 1 ... 3 {
            onboarding.proceed()
        }

        #expect(onboarding.step == .done)
        #expect(finishCount == 1)
    }

    @Test
    func `resumes on the welcome step and finishes once the permissions are granted`() async {
        var finishCount = 0
        let setup = OnboardingSetup(.microphone, grantedPause: .zero)
        setup.model.onFinish = { finishCount += 1 }

        setup.model.resume()

        #expect(setup.model.step == .welcome)
        #expect(setup.model.steps == [.welcome])
        #expect(!setup.model.canGoBack)

        setup.setStatus(.granted, for: .microphone)
        setup.model.permissionsDidChange()

        #expect(await Poll.until(timeout: .seconds(5)) { finishCount == 1 })
    }

    @Test
    func `starts over from the welcome step`() {
        let onboarding = model(FakePermissionProvider([.microphone: .granted, .accessibility: .granted]))

        onboarding.proceed()
        onboarding.practiceText = "Hello."
        onboarding.reset()

        #expect(onboarding.step == .welcome)
        #expect(onboarding.practiceText.isEmpty)
    }

    @Test(arguments: [(Permission.microphone, false), (.microphone, true), (.accessibility, false), (.accessibility, true)])
    func `stays on a permission revoked during the success pause`(permission: Permission, refreshesMonitor: Bool) async throws {
        let setup = OnboardingSetup(permission)

        let advance = try await setup.grant(permission)

        setup.setStatus(.denied, for: permission, refreshesMonitor: refreshesMonitor)
        setup.pause.release()
        await advance.value

        #expect(setup.model.step == .welcome)
        #expect(!setup.model.canProceed)
    }

    @Test(arguments: Navigation.allCases)
    func `invalidates a delayed advance before navigation and reentry`(navigation: Navigation) async throws {
        let setup = OnboardingSetup(.microphone)
        var finishCount = 0
        setup.model.onFinish = { finishCount += 1 }

        let advance = try await setup.grant(.microphone)

        navigate(navigation, in: setup.model)

        #expect(advance.isCancelled)

        setup.setStatus(.denied, for: .microphone)
        setup.model.reset()
        setup.setStatus(.granted, for: .microphone)
        setup.pause.release()
        await advance.value

        #expect(setup.model.step == .welcome)
        #expect(finishCount == (navigation == .finish ? 1 : 0))
    }

    @Test
    func `advances only for the latest permission notification`() async throws {
        let setup = OnboardingSetup(.microphone)

        let previous = try await setup.grant(.microphone)

        setup.model.permissionsDidChange()
        setup.pause.release()
        await previous.value
        let current = try #require(setup.model.advanceTask)
        await setup.pause.waitUntilPaused()

        #expect(previous.isCancelled)
        #expect(setup.model.step == .welcome)

        setup.pause.release()
        await current.value

        #expect(setup.model.step == .practice)
        #expect(!current.isCancelled)
    }

    @Test
    func `finishes only once when a granted permission still has a delayed advance`() async throws {
        let setup = OnboardingSetup(.microphone)
        var finishCount = 0
        setup.model.onFinish = { finishCount += 1 }

        setup.model.resume()
        let advance = try await setup.grant(.microphone)

        setup.model.finish()
        setup.pause.release()
        await advance.value

        #expect(finishCount == 1)
    }

    private func model(_ permissions: FakePermissionProvider) -> OnboardingModel {
        OnboardingModel(
            permissions: PermissionMonitor(provider: permissions),
            settings: .inMemory(usageSharing: .declined),
            grantedPause: .zero,
        )
    }

    private func navigate(_ navigation: Navigation, in model: OnboardingModel) {
        switch navigation {
        case .reset: model.reset()
        case .resume: model.resume()
        case .advance: model.proceed()
        case .finish: model.finish()
        }
    }
}

private struct OnboardingSetup {
    let model: OnboardingModel
    let pause: FakePause
    let permissions: PermissionMonitor

    private let provider: FakePermissionProvider

    init(_ permission: Permission, grantedPause: Duration? = nil) {
        let provider = FakePermissionProvider([.microphone: .granted, .accessibility: .granted])
        provider.setStatus(.denied, for: permission)

        let permissions = PermissionMonitor(provider: provider)
        let pause = FakePause()

        self.provider = provider
        self.permissions = permissions
        self.pause = pause
        guard let grantedPause else {
            model = OnboardingModel(
                permissions: permissions,
                settings: .inMemory(usageSharing: .declined),
                grantedPause: .zero,
                waitForPause: pause.wait,
            )

            return
        }

        model = OnboardingModel(
            permissions: permissions,
            settings: .inMemory(usageSharing: .declined),
            grantedPause: grantedPause,
        )
    }

    func setStatus(_ status: PermissionStatus, for permission: Permission, refreshesMonitor: Bool = true) {
        provider.setStatus(status, for: permission)

        guard refreshesMonitor else { return }

        permissions.refresh()
    }

    func grant(_ permission: Permission) async throws -> Task<Void, Never> {
        setStatus(.granted, for: permission)
        model.permissionsDidChange()

        let advance = try #require(model.advanceTask)
        await pause.waitUntilPaused()

        return advance
    }
}

private final class FakePause {
    private let pauses: AsyncStream<Void>
    private let pauseContinuation: AsyncStream<Void>.Continuation
    private var pending: [CheckedContinuation<Bool, Never>] = []

    init() {
        (pauses, pauseContinuation) = AsyncStream.makeStream(of: Void.self)
    }

    func wait(for _: Duration) async -> Bool {
        await withCheckedContinuation { continuation in
            pending.append(continuation)
            pauseContinuation.yield(())
        }
    }

    func waitUntilPaused() async {
        var iterator = pauses.makeAsyncIterator()
        _ = await iterator.next()
    }

    func release() {
        guard !pending.isEmpty else { return }

        pending.removeFirst().resume(returning: true)
    }
}
