// One answer of a hand-built history: when it was given, and the verdict of each of its rows.

import Foundation
import SarfQuiz

/// One answer as a hand-built history saves it: its time, and one verdict per
/// row. The parse card for تَنْصُرُ with the doer row wrong is five verdicts.
///
/// Used by: HandBuiltHistory, the stats tests.
struct HandBuiltAnswer {
    let answeredAt: Date
    let verdicts: [(category: JudgementCategory, isCorrect: Bool)]

    /// A parse card asking all five rows, the rows in `wrong` judged wrong.
    ///
    /// Used by: the stats tests, ResultsStreakTests.
    static func parseCard(at answeredAt: Date, wrong: Set<ParseAxis> = []) -> HandBuiltAnswer {
        HandBuiltAnswer(answeredAt: answeredAt,
                        verdicts: ParseAxisRule.all.map(\.axis).map { (JudgementCategory($0), !wrong.contains($0)) })
    }

    /// An answer with one verdict: a question judged as a whole, or one row alone.
    ///
    /// Used by: the stats tests, HandBuiltHistory.saveTally.
    static func one(_ category: JudgementCategory, _ isCorrect: Bool, at answeredAt: Date) -> HandBuiltAnswer {
        HandBuiltAnswer(answeredAt: answeredAt, verdicts: [(category, isCorrect)])
    }
}
