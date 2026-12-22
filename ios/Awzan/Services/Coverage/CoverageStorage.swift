// Where the student's coverage is kept between launches: the app's UserDefaults, or memory alone.

import Foundation

/// Somewhere a short text can be kept under a key and read back after a relaunch.
///
///     storage.setStoredText("beginner", forKey: "coverage.startingLevel")
///     storage.storedText(forKey: "coverage.startingLevel")       "beginner"
///
/// Used by: CoverageStore, AppModel.load (is handed one), AwzanApp (hands in the app's
/// UserDefaults).
protocol CoverageStorage: AnyObject {
    /// The text kept under `key`; nil when none is.
    func storedText(forKey key: String) -> String?
    /// Keeps `text` under `key`, or forgets what is there when it is nil.
    func setStoredText(_ text: String?, forKey key: String)
}

extension UserDefaults: CoverageStorage {
    func storedText(forKey key: String) -> String? {
        string(forKey: key)
    }

    func setStoredText(_ text: String?, forKey key: String) {
        set(text, forKey: key)
    }
}
