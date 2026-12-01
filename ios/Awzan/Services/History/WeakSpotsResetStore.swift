// Where the date weak spots count from is kept between launches: the app's UserDefaults, or a test's own.

import Foundation

/// Somewhere one date can be kept under a name and read back after a relaunch.
///
///     store.setDate(now, forKey: "weakSpots.countFrom")
///     store.date(forKey: "weakSpots.countFrom")       now
///
/// Used by: WeakSpotsReset (its one date), AppModel.load (the app's UserDefaults),
/// the weak spots reset tests (a store in memory).
protocol WeakSpotsResetStore: AnyObject {
    /// The date kept under `key`; nil when none is.
    func date(forKey key: String) -> Date?
    /// Keeps `date` under `key`, or forgets what is there when it is nil.
    func setDate(_ date: Date?, forKey key: String)
}

extension UserDefaults: WeakSpotsResetStore {
    func date(forKey key: String) -> Date? {
        object(forKey: key) as? Date
    }

    func setDate(_ date: Date?, forKey key: String) {
        set(date, forKey: key)
    }
}
