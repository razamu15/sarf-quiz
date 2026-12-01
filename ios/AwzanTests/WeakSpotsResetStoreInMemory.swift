// A store for the weak spots' reset date that keeps it in memory only, for the tests.

import Foundation
@testable import Awzan

/// Dates kept in a dictionary, so a test's reset leaves nothing on the device.
///
/// Used by: WeakSpotsResetTests, StatsRig, AppModelWeakSpotDrillTests.
final class WeakSpotsResetStoreInMemory: WeakSpotsResetStore {
    private(set) var dates: [String: Date] = [:]

    func date(forKey key: String) -> Date? { dates[key] }

    func setDate(_ date: Date?, forKey key: String) { dates[key] = date }
}
