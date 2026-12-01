// One cell of the student's answers, a judgement category in one verb form, as its drill reads it.

import SarfCore

// CHOICE: the cell alone, with no accuracy. The stats keep the numbers; the drill
// needs only which row or question, and which form.
/// A judgement category in one verb form: a cell of the student's answers that a
/// weak-spot drill practises.
///
///     voice · VII      the Voice row, asked of Form VII words
///     produce · II     Write the word, for Form II verbs
///
/// Used by: the stats' WeakSpotAccuracy (one per weak cell, read from saved
/// answers), its drill (JudgementCategoryInForm+DrillPlan, JudgementCategoryInForm+Drill).
public struct JudgementCategoryInForm: Hashable, Sendable {
    public let judgementCategory: JudgementCategory
    public let form: VerbForm

    public init(judgementCategory: JudgementCategory, form: VerbForm) {
        self.judgementCategory = judgementCategory
        self.form = form
    }
}
