// Accuracy of the doer rows by the pronoun the word really had: the cells of the Stats pronoun chart.

import Foundation
import SarfCore
import SarfQuiz

// CHOICE: a Gender, Person or Number row counts beside a doer row, under the word's
// own pronoun: each asks who the doer is, only split in three when the student asks
// the doer that way.
/// Right out of answered for each pronoun, over every row that asks who the doer
/// is: the doer row, or the Gender, Person and Number rows in its place. A pronoun
/// with no answer is absent, never 0 of 0.
///
///     هُمَا (3md)   14 of 20
///     أَنْتُمَا (2md)  9 of 17
///     answersWithUnknownValue   1   a row holding a pronoun this version doesn't know
///
/// Used by: StatsModel.Figures, for the stats segment's pronoun chart.
struct DoerAccuracyBySlot: Hashable, Sendable {
    let cells: [PronounSlot: Accuracy]
    let answersWithUnknownValue: Int

    /// The categories that ask who the doer is.
    ///
    /// Used by: init(of:answeredSince:).
    static let doerCategories: Set<String> = [
        JudgementCategory.doer.rawValue, JudgementCategory.gender.rawValue,
        JudgementCategory.person.rawValue, JudgementCategory.number.rawValue,
    ]

    /// Counts the doer rows among `rows` answered at or after `answeredSince`; nil
    /// counts every row.
    ///
    /// Used by: StatsModel.Figures.
    init(of rows: [VerdictRow], answeredSince: Date?) {
        var tallies: [PronounSlot: (correct: Int, answered: Int)] = [:]
        var answersWithUnknownValue = 0
        for row in rows where Self.doerCategories.contains(row.judgementCategory) {
            if let answeredSince, row.answeredAt < answeredSince { continue }
            // A doer row is only ever saved with its word's pronoun.
            guard let slotValue = row.slot else {
                preconditionFailure("a \(row.judgementCategory) row saved with no pronoun")
            }
            guard let slot = PronounSlot(rawValue: slotValue) else {
                answersWithUnknownValue += 1
                continue
            }
            tallies[slot, default: (correct: 0, answered: 0)].answered += 1
            if row.isCorrect {
                tallies[slot, default: (correct: 0, answered: 0)].correct += 1
            }
        }
        cells = tallies.mapValues { Accuracy(correct: $0.correct, answered: $0.answered) }
        self.answersWithUnknownValue = answersWithUnknownValue
    }
}
