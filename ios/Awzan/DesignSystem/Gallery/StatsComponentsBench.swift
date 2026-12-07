// The gallery's pages for the Stats and History components: tiles, mistake cards, the map, the pronoun chart and session rows.

import SwiftUI

/// The stats components with sample numbers, on four gallery pages, each packed to fit
/// one screen so a screenshot shows all of it.
///
/// CHOICE: four pages, not one, because the components fill four screens and a screenshot
/// does not scroll. Their ids are `stats-components`, `stats-components-map`,
/// `stats-components-history` and `stats-components-states`; StatsComponentsBenchTests pins them.
///
/// CHOICE: the components' previews draw these samples too, so each sample is written once.
///
/// Used by: DesignSystemGallery, as those four benches; the previews of StatTileGrid,
/// MistakeCard, AccuracyMap, PronounChart and SessionRow, for their samples.
enum StatsComponentsBench {
    // MARK: - Pages

    /// Tiles, then two mistake cards.
    ///
    /// Used by: the stats-components page.
    @MainActor static var mainPage: some View {
        VStack(alignment: .leading, spacing: Midad.space4) {
            StatTileGrid(StatsSamples.overviewTiles)
            SectionLabel("Your common mistakes")
            mistakesPage
        }
    }

    /// The map, then the pronoun chart.
    ///
    /// Used by: the stats-components-map page.
    @MainActor static var mapBenchPage: some View {
        VStack(alignment: .leading, spacing: Midad.space4) {
            SectionLabel("Where you're weak", note: "% right, by form")
            mapPage
            SectionLabel("Who the doer is", note: "% right, by pronoun")
            pronounPage
        }
    }

    /// The session rows.
    ///
    /// Used by: the stats-components-history page.
    @MainActor static var historyPage: some View {
        VStack(alignment: .leading, spacing: Midad.space4) {
            SectionLabel("History")
            sessionsPage
        }
    }

    /// The tiles with a value missing, a written mistake with no word or tip, and a
    /// new student's map.
    ///
    /// Used by: the stats-components-states page.
    @MainActor static var statesPage: some View {
        VStack(alignment: .leading, spacing: Midad.space4) {
            SectionLabel("A new student")
            StatTileGrid(StatsSamples.newStudentTiles)
            MistakeCard(StatsSamples.writeMistake)
            AccuracyMap(columns: StatsSamples.mapColumns, rows: StatsSamples.newStudentMapRows, key: StatsSamples.key)
        }
    }

    // MARK: - Pieces

    /// The overview's three tiles, then three with a value missing.
    ///
    /// Used by: StatTileGrid's previews.
    @MainActor static var tilesPage: some View {
        VStack(alignment: .leading, spacing: Midad.space2) {
            StatTileGrid(StatsSamples.overviewTiles)
            StatTileGrid(StatsSamples.newStudentTiles)
        }
    }

    /// A picked mistake and a many-pick one, each with its word and tip.
    ///
    /// Used by: mainPage; MistakeCard's previews.
    @MainActor static var mistakesPage: some View {
        VStack(alignment: .leading, spacing: Midad.space3) {
            MistakeCard(StatsSamples.voiceMistake)
            MistakeCard(StatsSamples.doerMistake)
        }
    }

    /// Five kinds of question over five forms.
    ///
    /// Used by: mapBenchPage; AccuracyMap's previews.
    @MainActor static var mapPage: some View {
        AccuracyMap(columns: StatsSamples.mapColumns, rows: StatsSamples.mapRows, key: StatsSamples.key)
    }

    /// The fourteen pronouns, one with too few answers.
    ///
    /// Used by: mapBenchPage; PronounChart's previews.
    @MainActor static var pronounPage: some View {
        PronounChart(numberHeads: StatsSamples.numberHeads, rows: StatsSamples.pronounRows, key: StatsSamples.key)
    }

    /// Four sessions and one that cannot be read, in a list group.
    ///
    /// Used by: historyPage; SessionRow's previews.
    @MainActor static var sessionsPage: some View {
        ListGroup {
            SessionRow("Sound verbs", subtitle: "Today 21:30 · Break down the word", score: "4 of 5") {}
            SessionRow("Custom", subtitle: "Yesterday · Write the word", score: "7 of 10") {}
            SessionRow("Drill the misses", subtitle: "Sun · Break down the word", score: "3 of 3") {}
            SessionRow.unreadable("A session this version can't read", subtitle: "Sat 18:02 · kept in its place")
        }
    }
}
