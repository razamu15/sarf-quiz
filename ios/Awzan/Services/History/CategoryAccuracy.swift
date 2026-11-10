// One judgement category's accuracy, over the saved verdicts or a run's own answers.

import SarfQuiz

/// One category's accuracy: Iʿrāb, 23 of 40.
///
/// Used by: StatsService.weakestCategory, Home's weakest question row,
/// ResultsModel.byQuestion and ResultsByQuestionSection (a run's own answers).
struct CategoryAccuracy: Hashable, Sendable {
    let judgementCategory: JudgementCategory
    let accuracy: Accuracy
}
