// One day of the trend chart: its date and its accuracy, or the fact that nothing was answered.

import Foundation

/// One day on the trend chart. `fraction` is nil when nothing was answered that day,
/// which is a gap in the line and never a zero.
///
///     TrendDay(date: monday, fraction: 0.8)
///     TrendDay(date: tuesday, fraction: nil)    // no answers
///
/// Used by: TrendChart, which draws a list of them; the gallery's StatsComponentsBench;
/// and TrendChartTests.
public struct TrendDay: Equatable, Sendable {
    /// Any moment of the day; the chart places the day by it.
    public let date: Date
    /// Accuracy that day from 0 to 1, or nil for a day with no answers.
    public let fraction: Double?

    /// - Parameter fraction: from 0 to 1, or nil. Anything else stops the app: a share
    ///   outside it is a bug in whatever counted it.
    public init(date: Date, fraction: Double?) {
        if let fraction { precondition((0...1).contains(fraction), "A day's fraction is 0 to 1, not \(fraction)") }
        self.date = date
        self.fraction = fraction
    }
}

/// A day that has an accuracy, as the chart plots it.
///
/// Used by: TrendDay.runs, TrendChart and TrendChartTests.
struct TrendPoint: Equatable {
    let date: Date
    let fraction: Double
}

extension TrendDay {
    /// The days with answers, split into stretches of consecutive days. A day with no answers
    /// ends a stretch, and so does a calendar day missing from the list, so the chart never
    /// draws a line across days it knows nothing about.
    ///
    ///     // [Mon 0.8, Tue 0.7, Wed nil, Thu 0.9] -> [[Mon, Tue], [Thu]]
    ///
    /// Used by: TrendChart, one line per stretch; TrendChartTests.
    static func runs(_ days: [TrendDay], calendar: Calendar) -> [[TrendPoint]] {
        var runs: [[TrendPoint]] = []
        var previous: TrendDay?
        for day in days {
            guard let fraction = day.fraction else {
                previous = day
                continue
            }
            let continuesPrevious = previous.map { before in
                before.fraction != nil
                    && calendar.date(byAdding: .day, value: 1, to: before.date)
                        .map { calendar.isDate($0, inSameDayAs: day.date) } == true
            } ?? false
            let point = TrendPoint(date: day.date, fraction: fraction)
            if continuesPrevious, !runs.isEmpty {
                runs[runs.count - 1].append(point)
            } else {
                runs.append([point])
            }
            previous = day
        }
        return runs
    }
}
