// A verb type breakdown folded to the groups a student picks, at the read boundary.

import SarfCore

extension GroupedAccuracy where Row == BreakdownRow {
    // CHOICE: folded here, over a breakdown already read, so the saved rows and the
    // breakdown keep the engine's type.
    /// A verb type breakdown folded to the groups a student picks, each group's
    /// types summed, in `VerbTypeGroup`'s order. A group with no answers has no row;
    /// the count left out as unknown carries over.
    ///
    ///     ajwaf_waw 6 of 10 · ajwaf_ya 3 of 5   →   ajwaf 9 of 15
    ///
    /// Used by: the stats segment's verb type bars.
    func foldedToVerbTypeGroups() -> GroupedAccuracy<VerbTypeGroupAccuracy> {
        var tallies: [VerbTypeGroup: (correct: Int, answered: Int)] = [:]
        for row in rows {
            guard case .verbType(let verbType) = row.breakdownGroup else {
                preconditionFailure("only a breakdown by verb type folds to verb type groups, not \(row.breakdownGroup)")
            }
            tallies[verbType.group, default: (correct: 0, answered: 0)].correct += row.accuracy.correct
            tallies[verbType.group, default: (correct: 0, answered: 0)].answered += row.accuracy.answered
        }
        let folded = VerbTypeGroup.allCases.compactMap { verbTypeGroup -> VerbTypeGroupAccuracy? in
            guard let tally = tallies[verbTypeGroup] else { return nil }
            return VerbTypeGroupAccuracy(verbTypeGroup: verbTypeGroup,
                                         accuracy: Accuracy(correct: tally.correct, answered: tally.answered))
        }
        return GroupedAccuracy<VerbTypeGroupAccuracy>(rows: folded, answersWithUnknownValue: answersWithUnknownValue)
    }
}
