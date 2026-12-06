package import Foundation

package enum AppIdentity {
    package static let bundleIdentifier = "com.okoflow.waft"

    private static let name = "Waft"

    package static var storageIdentifier: String {
        storageIdentifier(running: Bundle.main.bundleIdentifier)
    }

    package static var supportDirectory: URL {
        URL.applicationSupportDirectory.appending(path: supportFolderName(for: storageIdentifier), directoryHint: .isDirectory)
    }

    static func storageIdentifier(running: String?) -> String {
        guard let running else { return bundleIdentifier }

        return running
    }

    static func supportFolderName(for storageIdentifier: String) -> String {
        guard storageIdentifier != bundleIdentifier else { return name }

        return "\(name) (\(storageIdentifier))"
    }
}
