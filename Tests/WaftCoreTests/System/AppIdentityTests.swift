import Testing
@testable import WaftCore

struct AppIdentityTests {
    @Test(arguments: [
        (AppIdentity.bundleIdentifier, "Waft"),
        (nil, "Waft"),
        ("com.okoflow.waft.preview", "Waft (com.okoflow.waft.preview)"),
    ] as [(String?, String)])
    func `keeps the data of a copy with another bundle identifier in a folder of its own`(running: String?, folder: String) {
        let identifier = AppIdentity.storageIdentifier(running: running)

        #expect(AppIdentity.supportFolderName(for: identifier) == folder)
    }
}
