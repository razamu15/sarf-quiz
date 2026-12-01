// One saved answer of a hand-built history with a single row, of any word and quiz type.

import Foundation
import SarfCore
import SarfQuiz

/// One answer of one row, of its own word and quiz type: Write the word for a
/// Form I hollow verb, wrong, at 21:31.
///
/// Used by: HandBuiltHistory.saveRows, the breakdown, weak spot and quiz type tests.
struct HandBuiltRow {
    let wordSpec: WordSpec
    let quizType: QuizType
    let judgementCategory: JudgementCategory
    let isCorrect: Bool
    let answeredAt: Date

    /// `count` copies of one row, `correct` of them right: 3 right of 5.
    ///
    /// Used by: the breakdown, weak spot and quiz type tests.
    static func tally(_ wordSpec: WordSpec, _ quizType: QuizType, _ judgementCategory: JudgementCategory,
                      correct: Int, of count: Int, at answeredAt: Date) -> [HandBuiltRow] {
        (0..<count).map { index in
            HandBuiltRow(wordSpec: wordSpec, quizType: quizType, judgementCategory: judgementCategory,
                         isCorrect: index < correct, answeredAt: answeredAt)
        }
    }
}
