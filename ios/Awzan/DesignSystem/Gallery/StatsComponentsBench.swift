// The gallery's pages for the Stats and History components: tiles, accuracy bars, trend chart, week bars and session rows.

import SwiftUI

/// The four stats components with sample numbers, on four gallery pages, each packed to fit
/// one screen so a screenshot shows all of it. The words and numbers are the stats plan's
/// mock-ups; the days are a fixed 30 days, so the page looks the same on any date.
///
/// CHOICE: four pages, not one, because the components fill four screens and a screenshot
/// does not scroll. Their ids are `stats-components`, `stats-components-trend`, `stats-components-history` and `stats-components-states`;
/// StatsComponentsBenchTests pins them.
///
/// CHOICE: the components' previews draw these samples too, so each sample is written once.
///
/// Used by: DesignSystemGallery, as those four benches; the previews of StatTileGrid,
/// AccuracyBarGroup, TrendChart, WeekBars and SessionRow, for their samples.
enum StatsComponentsBench {
    // MARK: - Pages

    /// Tiles, then the question bars.
    ///
    /// Used by: the stats-components page.
    @MainActor static var mainPage: some View {
        VStack(alignment: .leading, spacing: Midad.space4) {
            StatTileGrid(StatsSamples.overviewTiles)
            SectionLabel("By question")
            barsPage
        }
    }

    /// The trend with two gaps, with lone days, and with no answers at all.
    ///
    /// Used by: the stats-components-trend page.
    @MainActor static var trendBenchPage: some View {
        VStack(alignment: .leading, spacing: Midad.space4) {
            SectionLabel("Last 30 days · two gaps")
            trendCard(StatsSamples.twoGaps, summary: StatsSamples.twoGapsSummary)
            SectionLabel("Mostly empty")
            trendCard(StatsSamples.loneDays, summary: "Accuracy on four days of the last 30")
            SectionLabel("No answers at all")
            trendCard(StatsSamples.noAnswers, summary: "No answers in the last 30 days")
        }
    }

    /// The week bars and the session rows.
    ///
    /// Used by: the stats-components-history page.
    @MainActor static var historyPage: some View {
        VStack(alignment: .leading, spacing: Midad.space4) {
            SectionLabel("Sessions per week")
            weeksPage
            SectionLabel("History")
            sessionsPage
        }
    }

    /// The tiles with a value missing, and bars that each open.
    ///
    /// Used by: the stats-components-states page.
    @MainActor static var statesPage: some View {
        VStack(alignment: .leading, spacing: Midad.space4) {
            SectionLabel("A new student")
            StatTileGrid(StatsSamples.newStudentTiles)
            SectionLabel("By form · each opens")
            AccuracyBarGroup(StatsSamples.formBars) { _ in }
        }
    }

    // MARK: - Pieces

    /// The overview's four tiles, then three with a value missing.
    ///
    /// Used by: StatTileGrid's previews.
    @MainActor static var tilesPage: some View {
        VStack(alignment: .leading, spacing: Midad.space2) {
            StatTileGrid(StatsSamples.overviewTiles)
            StatTileGrid(StatsSamples.newStudentTiles)
        }
    }

    /// Four bars with a detail, one with its Arabic, and a 0% and a 100%.
    ///
    /// Used by: mainPage; AccuracyBarGroup's previews.
    @MainActor static var barsPage: some View {
        AccuracyBarGroup(StatsSamples.questionBars)
    }

    /// The two-gap trend on a card.
    ///
    /// Used by: TrendChart's previews.
    @MainActor static var trendPage: some View {
        VStack(alignment: .leading, spacing: Midad.space4) {
            trendCard(StatsSamples.twoGaps, summary: StatsSamples.twoGapsSummary)
            trendCard(StatsSamples.loneDays, summary: "Accuracy on four days of the last 30")
        }
    }

    /// Six weeks of sessions, one of them empty, on a card.
    ///
    /// Used by: morePage; WeekBars's previews.
    @MainActor static var weeksPage: some View {
        WeekBars(weeks: StatsSamples.weeks, accessibilitySummary: "Sessions per week: 4, 6, 0, 9, 7, 5")
            .statsCardSurface()
    }

    /// Four sessions and one that cannot be read, in a list group.
    ///
    /// Used by: morePage; SessionRow's previews.
    @MainActor static var sessionsPage: some View {
        ListGroup {
            SessionRow("Sound verbs", subtitle: "Today 21:30 · Parse the word", score: "4 of 5") {}
            SessionRow("Custom", subtitle: "Yesterday · Write the word", score: "7 of 10") {}
            SessionRow("Drill the misses", subtitle: "Sun · Parse the word", score: "3 of 3") {}
            SessionRow.unreadable("A session this version can't read", subtitle: "Sat 18:02 · kept in its place")
        }
    }

    @MainActor private static func trendCard(_ days: [TrendDay], summary: String) -> some View {
        TrendChart(days: days, accessibilitySummary: summary, calendar: StatsSamples.calendar)
            .statsCardSurface()
    }
}
