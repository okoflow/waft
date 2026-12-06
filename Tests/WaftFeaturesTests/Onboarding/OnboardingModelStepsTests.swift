import Testing
import WaftCore
@testable import WaftFeatures

struct OnboardingModelStepsTests {
    @Test(arguments: [
        ([Permission: PermissionStatus](), false, [.welcome, .practice, .done] as [OnboardingModel.Step]),
        ([.microphone: .granted, .accessibility: .granted], false, [.welcome, .practice, .done]),
        ([.accessibility: .granted], true, [.welcome]),
    ])
    func `lists the steps it shows`(statuses: [Permission: PermissionStatus], resumes: Bool, steps: [OnboardingModel.Step]) {
        let onboarding = model(FakePermissionProvider(statuses))

        if resumes {
            onboarding.resume()
        }

        #expect(onboarding.steps == steps)
    }

    private func model(_ permissions: FakePermissionProvider) -> OnboardingModel {
        OnboardingModel(permissions: PermissionMonitor(provider: permissions), settings: .inMemory(usageSharing: .declined))
    }
}
