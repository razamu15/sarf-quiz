// What the grading tests read off a parse card: its rows, its answer's row judgements, and the picks that get every row right.

@testable import SarfQuiz

/// A card's rows, or nil if it isn't a parse card.
///
/// Used by: GradingTests, GradingSmokeTests, AnswerVerdictsTests, GradingStopTests;
/// ParseQuestionSmokeTests; QuizRunAnsweringTests; DrillPresetPlanSmokeTests and
/// DrillPresetNoWordTwiceTests, which read a drill's doer rows; WeakSpotDrillTests,
/// which counts the cards asking a spot's row.
func parseRows(of question: Question) -> [AxisRow]? {
    guard case .parse(let rows) = question.response else { return nil }
    return rows
}

/// An answer's row judgements, or nil if it isn't a parse answer.
///
/// Used by: GradingTests, GradingSmokeTests, ParseQuestionSmokeTests.
func rowJudgements(of answer: Answer) -> [AxisJudgement]? {
    guard case .parse(let judgements) = answer.given else { return nil }
    return judgements
}

/// The picks that answer every row of a card right, as the screen sends them:
/// a many-pick row's right chips, a one-pick row's first right chip.
///
///     تَنْصُرُ    form [i] · tense [mudari] · mood [raf] · voice [malum] · doer [p3fs, p2ms]
///     يُكْتَبُ    form [i], though IV is right too
///
/// Used by: GradingTests, GradingSmokeTests, AnswerVerdictsTests and
/// GradingStopTests, which then change one row; ParseQuestionSmokeTests,
/// QuizRunAnsweringTests and TipLookupSweepTests.
func rightPicks(for rows: [AxisRow]) -> [ParseAxis: Set<OptionKey>] {
    // CHOICE: a one-pick row gets its first right chip, as a tap would, since
    // grade() stops on two picks there.
    Dictionary(uniqueKeysWithValues: rows.map { row in
        switch row.selectionRule {
        case .one:  (row.axis, Set(row.correctKeys.prefix(1)))
        case .many: (row.axis, Set(row.correctKeys))
        }
    })
}
