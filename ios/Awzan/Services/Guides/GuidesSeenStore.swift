// Where the guides' seen facts are kept between launches: the app's UserDefaults, or a test's own.

import Foundation

/// Somewhere a short stored name can be kept under a key and read back after a relaunch.
///
///     store.setStoredName("skipped", forKey: "guides.quiz.identify")
///     store.storedName(forKey: "guides.quiz.identify")       "skipped"
///
/// Used by: GuidesSeen (its facts), AppModel.load (the app's UserDefaults), the
/// guides' tests (a store in memory).
protocol GuidesSeenStore: AnyObject {
    /// The name kept under `key`; nil when none is.
    func storedName(forKey key: String) -> String?
    /// Keeps `name` under `key`, or forgets what is there when it is nil.
    func setStoredName(_ name: String?, forKey key: String)
}

extension UserDefaults: GuidesSeenStore {
    func storedName(forKey key: String) -> String? {
        string(forKey: key)
    }

    func setStoredName(_ name: String?, forKey key: String) {
        set(name, forKey: key)
    }
}
