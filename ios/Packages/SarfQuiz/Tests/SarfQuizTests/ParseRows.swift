// What the grading tests read off a parse card: its rows, its answer's row judgements, and the picks that get every row right.

@testable import SarfQuiz

/// A card's rows, or nil if it isn't a parse card.
///
/// Used by: GradingTests, GradingSmokeTests, AnswerVerdictsTests, GradingStopTests.
func parseRows(of question: Question) -> [AxisRow]? {
    guard case .parse(let rows) = question.response else { return nil }
    return rows
}

/// An answer's row judgements, or nil if it isn't a parse answer.
///
/// Used by: GradingTests, GradingSmokeTests.
func rowJudgements(of answer: Answer) -> [AxisJudgement]? {
    guard case .parse(let judgements) = answer.given else { return nil }
    return judgements
}

/// The picks that answer every row of a card right: each row's right chips.
///
///     تَنْصُرُ    form [i] · tense [mudari] · mood [raf] · voice [malum] · doer [p3fs, p2ms]
///
/// Used by: GradingTests, GradingSmokeTests, AnswerVerdictsTests and
/// GradingStopTests, which then change one row.
func rightPicks(for rows: [AxisRow]) -> [ParseAxis: Set<OptionKey>] {
    Dictionary(uniqueKeysWithValues: rows.map { ($0.axis, Set($0.correctKeys)) })
}
