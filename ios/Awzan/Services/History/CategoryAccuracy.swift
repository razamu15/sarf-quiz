// One judgement category's accuracy, over a run's own answers.

import SarfQuiz

// FUTURE FIX, CategoryAccuracy's home: only Results reads it now, so it could move
// from the history service to Results.
/// One category's accuracy: Iʿrāb, 23 of 40.
///
/// Used by: ResultsModel.byQuestion (a row per category, counted from the run's own answers)
/// and ResultsByQuestionSection.
struct CategoryAccuracy: Hashable, Sendable {
    let judgementCategory: JudgementCategory
    let accuracy: Accuracy

    /// Whether `one` did worse than `other`: the weaker accuracy, then at a tie the
    /// category first in case order.
    ///
    ///     doer 0/2 · form 0/1 · tense 1/2 · voice 1/2   in that order
    ///
    /// Used by: ResultsModel.byQuestion (worst first).
    static func isWeaker(_ one: CategoryAccuracy, _ other: CategoryAccuracy) -> Bool {
        if Accuracy.isWeaker(one.accuracy, other.accuracy) { return true }
        if Accuracy.isWeaker(other.accuracy, one.accuracy) { return false }
        let caseOrder = JudgementCategory.allCases
        return caseOrder.firstIndex(of: one.judgementCategory)! < caseOrder.firstIndex(of: other.judgementCategory)!
    }
}
