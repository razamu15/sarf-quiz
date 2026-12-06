// Accuracy of every kind of question in every form it was answered in: the cells the weak spots and the Stats map are read from.

import Foundation
import SarfCore
import SarfQuiz

/// Right out of answered, for every judgement category in every form it has an
/// answer in. A pair with no answer is absent, never 0 of 0.
///
///     voice · VII   12 of 31
///     doer · I      40 of 52
///     answersWithUnknownValue   3   rows holding a category or form this version doesn't know
///
/// Used by: StatsService.weakSpots (the weakest few cells), the stats segment's map
/// (every cell).
struct CategoryInFormAccuracy: Hashable, Sendable {
    let cells: [JudgementCategoryInForm: Accuracy]
    let answersWithUnknownValue: Int

    /// Counts `rows` answered at or after `answeredSince`; nil counts every row.
    ///
    /// Used by: StatsService.weakSpots(of:upTo:minimumAnswers:answeredSince:), StatsModel.Figures.
    init(of rows: [VerdictRow], answeredSince: Date?) {
        var tallies: [JudgementCategoryInForm: (correct: Int, answered: Int)] = [:]
        var answersWithUnknownValue = 0
        for row in rows {
            if let answeredSince, row.answeredAt < answeredSince { continue }
            guard let category = JudgementCategory(rawValue: row.judgementCategory),
                  let form = VerbForm(rawValue: row.form) else {
                answersWithUnknownValue += 1
                continue
            }
            let cell = JudgementCategoryInForm(judgementCategory: category, form: form)
            tallies[cell, default: (correct: 0, answered: 0)].answered += 1
            if row.isCorrect {
                tallies[cell, default: (correct: 0, answered: 0)].correct += 1
            }
        }
        cells = tallies.mapValues { Accuracy(correct: $0.correct, answered: $0.answered) }
        self.answersWithUnknownValue = answersWithUnknownValue
    }
}
