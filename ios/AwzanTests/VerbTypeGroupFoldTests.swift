// The verb type fold: a breakdown by engine type summed into the groups a student picks, at the read boundary.

import Foundation
import SarfCore
import SarfQuiz
import SwiftData
import Testing
@testable import Awzan

@MainActor
@Suite("Folding verb types to their groups")
struct VerbTypeGroupFoldTests {
    private let answeredAt = HistoryContainer.answeredAt

    /// Hollow with wāw at 6 of 10 and hollow with yāʾ at 3 of 5, beside sound at 2 of 2.
    ///
    /// Used by: the tests below.
    private func hollowAndSound() throws -> HandBuiltHistory {
        let history = try HandBuiltHistory()
        try history.saveRows(HandBuiltRow.tally(try SampleWords.said(), .identify, .form, correct: 6, of: 10, at: answeredAt)
                             + HandBuiltRow.tally(try SampleWords.walked(), .identify, .form, correct: 3, of: 5, at: answeredAt)
                             + HandBuiltRow.tally(try SampleWords.wrote(.i), .identify, .form, correct: 2, of: 2, at: answeredAt),
                             startedAt: answeredAt)
        return history
    }

    /// The breakdown of `history` by verb type in Parse the word.
    ///
    /// Used by: the tests below.
    private func byVerbType(_ history: HandBuiltHistory) throws -> GroupedAccuracy<BreakdownRow> {
        try history.stats(try LocalClock.calendar(LocalClock.utc)).accuracy(by: .verbType, in: .identify)
    }

    /// The breakdown keeps the engine's types; the fold sums them into ajwaf, in the groups' order.
    @Test func theTwoHollowTypesFoldIntoOneGroup() throws {
        let breakdown = try byVerbType(try hollowAndSound())
        #expect(breakdown.rows.map(\.breakdownGroup) == [.verbType(.salim), .verbType(.ajwafWaw), .verbType(.ajwafYa)])
        #expect(breakdown.foldedToVerbTypeGroups() == GroupedAccuracy(rows: [
            VerbTypeGroupAccuracy(verbTypeGroup: .salim, accuracy: Accuracy(correct: 2, answered: 2)),
            VerbTypeGroupAccuracy(verbTypeGroup: .ajwaf, accuracy: Accuracy(correct: 9, answered: 15)),
        ], answersWithUnknownValue: 0))
    }

    /// Answers under a verb type this version doesn't know stay counted as unknown
    /// after the fold, never folded into a group.
    @Test func theUnknownCountCarriesOver() throws {
        let history = try hollowAndSound()
        for row in try history.context.fetch(FetchDescriptor<SavedVerdict>()) where row.verbType == "ajwaf_ya" {
            row.verbType = "ajwaf_mixed"
        }
        try history.context.save()
        #expect(try byVerbType(history).foldedToVerbTypeGroups() == GroupedAccuracy(rows: [
            VerbTypeGroupAccuracy(verbTypeGroup: .salim, accuracy: Accuracy(correct: 2, answered: 2)),
            VerbTypeGroupAccuracy(verbTypeGroup: .ajwaf, accuracy: Accuracy(correct: 6, answered: 10)),
        ], answersWithUnknownValue: 5))
    }

    @Test func nothingFoldsToNothing() throws {
        #expect(try byVerbType(try HandBuiltHistory()).foldedToVerbTypeGroups()
                == GroupedAccuracy(rows: [], answersWithUnknownValue: 0))
    }
}
