// One judgement category's accuracy over the saved verdicts.

import SarfQuiz

/// One category's accuracy: Iʿrāb, 23 of 40.
///
/// Used by: StatsService.weakestCategory, Home's weakest question row.
struct CategoryAccuracy: Hashable, Sendable {
    let judgementCategory: JudgementCategory
    let accuracy: Accuracy
}
