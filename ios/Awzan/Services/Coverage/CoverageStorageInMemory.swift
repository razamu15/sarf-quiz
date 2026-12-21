// A coverage storage that lasts only as long as it is held, for tests and previews.

/// Keeps the coverage's texts in memory, so nothing is saved and nothing is found at launch.
///
/// Used by: AppModel.load, unless it is handed another; previews; CoverageStoreTests.
final class CoverageStorageInMemory: CoverageStorage {
    private(set) var texts: [String: String] = [:]

    func storedText(forKey key: String) -> String? { texts[key] }

    func setStoredText(_ text: String?, forKey key: String) { texts[key] = text }
}
