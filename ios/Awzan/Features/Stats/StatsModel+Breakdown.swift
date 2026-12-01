// One quiz type's bars on the stats segment: accuracy by each fact of its answers, and its weakest verbs.

import Foundation
import SarfCore
import SarfQuiz

extension StatsModel {
    /// One quiz type's bars: right out of answered by each fact of its answers, verb
    /// types as the engine keeps them, and its weakest verbs.
    ///
    ///     identify   by form I 40 of 52 · II 12 of 30 · …   weakest verbs قول 3 of 9 · …
    ///
    /// Used by: Figures.breakdowns (one per quiz type), the StatsWording extension
    /// that words the breakdown.
    struct Breakdown: Equatable, Sendable {
        let quizType: QuizType
        /// How many rows the quiz type has: none means no bar at all.
        let verdictRowCount: Int
        /// Each dimension's bars but the verb's, which are `weakestVerbs`.
        let accuracyByDimension: [BreakdownDimension: GroupedAccuracy<BreakdownRow>]
        /// The verbs with at least `verbMinimumAnswers` answers, weakest first, at
        /// most `verbCount` of them.
        let weakestVerbs: [VerbAccuracy]
        /// How many verbs were answered at all in the quiz type.
        let verbsAnswered: Int

        /// The bars of `rows`, which are all of `quizType`. Call it off the main actor.
        ///
        /// Used by: Figures.init.
        init(quizType: QuizType, rows: [VerdictRow], lexicon: LexiconService) {
            self.quizType = quizType
            verdictRowCount = rows.count
            var accuracyByDimension: [BreakdownDimension: GroupedAccuracy<BreakdownRow>] = [:]
            for dimension in BreakdownDimension.allCases where dimension != .root {
                accuracyByDimension[dimension] = StatsService.accuracy(by: dimension, in: quizType, of: rows)
            }
            self.accuracyByDimension = accuracyByDimension
            let byRoot = StatsService.accuracy(by: .root, in: quizType, of: rows).rows
            verbsAnswered = byRoot.count
            weakestVerbs = byRoot.filter { $0.accuracy.answered >= StatsModel.verbMinimumAnswers }
                .sorted(by: Self.isWeakerVerb)
                .prefix(StatsModel.verbCount)
                .map { row in
                    let rootKey = Self.rootKey(of: row)
                    return VerbAccuracy(rootKey: rootKey, meaning: Self.meaning(of: rootKey, in: lexicon),
                                        accuracy: row.accuracy)
                }
        }

        /// One dimension's bars, in its type's case order. Not the verb's.
        ///
        /// Used by: the StatsWording extension that words the breakdown.
        func accuracy(by dimension: BreakdownDimension) -> GroupedAccuracy<BreakdownRow> {
            guard let accuracy = accuracyByDimension[dimension] else {
                preconditionFailure("\(dimension) has no bars of its own: the verbs are weakestVerbs")
            }
            return accuracy
        }

        /// Whether one root's row did worse than another's: the weaker accuracy, then
        /// the root's key.
        ///
        /// Used by: init.
        private static func isWeakerVerb(_ one: BreakdownRow, _ other: BreakdownRow) -> Bool {
            if Accuracy.isWeaker(one.accuracy, other.accuracy) { return true }
            if Accuracy.isWeaker(other.accuracy, one.accuracy) { return false }
            return rootKey(of: one) < rootKey(of: other)
        }

        /// The root a row of the breakdown by root is of.
        ///
        /// Used by: init, isWeakerVerb.
        private static func rootKey(of row: BreakdownRow) -> String {
            guard case .root(let rootKey) = row.breakdownGroup else {
                preconditionFailure("a breakdown by root holds \(row.breakdownGroup)")
            }
            return rootKey
        }

        // CHOICE: a root is named by the meaning of its first form in the lexicon,
        // "to help" for نصر, beside its letters, since its answers may come from any
        // of its forms and a bar has no room for each.
        /// What the root means, or nil when it is no longer in the lexicon.
        ///
        ///     نصر   to help
        ///
        /// Used by: init.
        private static func meaning(of rootKey: String, in lexicon: LexiconService) -> String? {
            guard let root = lexicon.root(forKey: rootKey), let firstForm = root.recordedForms.first else { return nil }
            return root.forms[firstForm]?.gloss
        }
    }

    /// One verb's accuracy in a quiz type, with what its root means.
    ///
    ///     قول   to say   3 of 9
    ///
    /// Used by: Breakdown.weakestVerbs, the StatsWording extension that words the breakdown.
    struct VerbAccuracy: Equatable, Sendable {
        let rootKey: String
        /// Nil for a root no longer in the lexicon.
        let meaning: String?
        let accuracy: Accuracy
    }
}
