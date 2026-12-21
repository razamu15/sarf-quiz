// Home's Quick practice on what the student has covered: the tables it asks, Start, and how much is covered.

import SarfCore
import SarfQuiz
import SwiftUI

/// The Quick practice card for a student part way through: one table by its name and first
/// words, or several by name with a line naming the verbs. Under Start, how many tables are
/// covered and a way to add the next.
///
/// Used by: the Home screen.
struct HomeCoveredPracticeSection: View {
    /// The tables Quick practice asks, in teaching order; empty when none covered is a chart.
    let askedTables: [CoveredTable]
    let coverage: Coverage
    let examples: CoverageExamples
    let playableTypes: [VerbType]
    /// Why the mix can't start; nil when it can.
    let cannotStart: HomeModel.CannotStartReason?
    let start: () -> Void
    /// Opens the sheet of what is not covered yet on a topic.
    let add: (NotCoveredYetTopic) -> Void

    var body: some View {
        let topicToAdd = Self.topicToAdd(to: coverage)
        TopicsStartCard(title: HomeWording.quickPracticeTitle,
                        description: HomeWording.coveredLine(askedTableCount: askedTables.count),
                        topics: askedTables.map(\.term.english),
                        words: askedTables.count == 1 ? examples.words(for: askedTables[0]) : [],
                        note: askedTables.count > 1
                            ? HomeWording.coveredVerbsLine(coverage, playableTypes: playableTypes) : nil,
                        startLabel: HomeWording.start,
                        startDisabledReason: startDisabledReason,
                        foot: CardFootLink(HomeWording.tablesCoveredLine(coverage, adding: topicToAdd)) { add(topicToAdd) },
                        start: start)
    }

    private var startDisabledReason: String? {
        askedTables.isEmpty ? HomeWording.noTableToAsk : cannotStart?.explanationForTheCoveredMix
    }

    // CHOICE: with every table covered and some verbs or forms not, Add opens the verbs, since
    // the sheet of tables would have nothing to add.
    /// The topic the sheet opens on.
    ///
    /// Used by: body; HomeCoveredWordingTests.
    static func topicToAdd(to coverage: Coverage) -> NotCoveredYetTopic {
        coverage.tablesNotCovered.isEmpty ? .verbs : .tables
    }
}
