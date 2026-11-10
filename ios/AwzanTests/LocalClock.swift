// Calendars in named time zones, and the instants their wall clocks show, for the tests that cross a local midnight.

import Foundation
import Testing

/// A Gregorian calendar in one time zone, and an instant read off its wall clock.
///
///     LocalClock.time(LocalClock.newYork, 11, 3, 23, 30)    3 Nov 2026 23:30 in New York, 04:30 on 4 Nov in UTC
///
/// Used by: the stats tests, HistoryRoundTripTests, ResultsStreakTests.
enum LocalClock {
    static let newYork = "America/New_York"
    static let london = "Europe/London"
    static let utc = "UTC"

    /// The Gregorian calendar of a time zone, or the test fails.
    ///
    /// Used by: `time` below, and every stats test, to read the stats in that zone.
    static func calendar(_ zone: String) throws -> Calendar {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = try #require(TimeZone(identifier: zone), "\(zone) is not a time zone")
        return calendar
    }

    /// The instant a clock in `zone` shows at this time in 2026. Never an hour a
    /// clock change skips or repeats.
    ///
    /// Used by: every stats test, for when each answer was given and when it is read.
    static func time(_ zone: String, _ month: Int, _ day: Int, _ hour: Int, _ minute: Int,
                     _ second: Int = 0) throws -> Date {
        let components = DateComponents(year: 2026, month: month, day: day, hour: hour, minute: minute, second: second)
        return try #require(try calendar(zone).date(from: components))
    }
}
