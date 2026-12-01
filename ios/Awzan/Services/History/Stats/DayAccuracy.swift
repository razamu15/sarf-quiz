// One local day of the trend: the day, and right out of answered that day, or nil on a day with no answers.

import Foundation

/// One local day of the accuracy trend. `accuracy` is nil on a day with no
/// answers, so the line has a gap there, never a 0.
///
///     3 Nov   23 of 40
///     4 Nov   nil          nothing answered
///
/// Used by: StatsService.accuracyPerDay, the stats segment's trend line (StatsModel.Figures).
struct DayAccuracy: Hashable, Sendable {
    /// The instant the local day starts, in the calendar the stats were read in.
    let dayStart: Date
    let accuracy: Accuracy?
}
