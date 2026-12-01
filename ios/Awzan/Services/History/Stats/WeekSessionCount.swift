// One week of the trend's bars: the week, and how many sessions started in it.

import Foundation

/// One week of the trend's bars: how many sessions started in it. A week with
/// none is 0: no session is a count, not a gap.
///
///     week of 2 Nov   4
///
/// Used by: StatsService.sessionsPerWeek, the stats segment's week bars.
struct WeekSessionCount: Hashable, Sendable {
    /// The instant the week starts, on the first weekday of the calendar the stats were read in.
    let weekStart: Date
    let sessionCount: Int
}
