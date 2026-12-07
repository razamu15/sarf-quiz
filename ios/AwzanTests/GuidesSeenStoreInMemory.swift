// A store for the guides' seen facts that keeps them in memory only, for the tests.

@testable import Awzan

/// Names kept in a dictionary, so a test's guides leave nothing on the device.
///
/// Used by: GuidesSeenTests, WelcomeVisitTests, WelcomeModelTests, QuizGuideTests.
final class GuidesSeenStoreInMemory: GuidesSeenStore {
    private(set) var names: [String: String] = [:]

    func storedName(forKey key: String) -> String? { names[key] }

    func setStoredName(_ name: String?, forKey key: String) { names[key] = name }
}
