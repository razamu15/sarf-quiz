// The stats segment's trend: accuracy on each of the last 30 days, and quizzes in each of the last 8 weeks.

import SwiftUI

/// The last 30 days as a line, a day with no answers a gap, and under it the
/// quizzes of each of the last 8 weeks as bars. A chart with nothing to draw is a
/// line of words instead.
///
/// Used by: StatsSegment.
struct StatsTrendSection: View {
    let trend: StatsModel.TrendPanel
    let weeks: StatsModel.WeekPanel
    /// The calendar the days are counted in, so one point follows another.
    let calendar: Calendar

    var body: some View {
        VStack(alignment: .leading, spacing: Midad.space1) {
            SectionLabel(StatsWording.trendHeading)
            VStack(alignment: .leading, spacing: Midad.space3) {
                switch trend {
                case .chart(let days, let summary):
                    TrendChart(days: days, accessibilitySummary: summary, calendar: calendar)
                        .environment(\.locale, StatsWording.dateLocale)
                    Hint(StatsWording.trendGapNote)
                case .empty(let line):
                    Hint(line)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .statsCardSurface()
            SectionLabel(StatsWording.weeksHeading)
                .padding(.top, Midad.space3)
            Group {
                switch weeks {
                case .bars(let counts, let summary):
                    WeekBars(weeks: counts, accessibilitySummary: summary)
                case .empty(let line):
                    Hint(line)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .statsCardSurface()
        }
    }
}
