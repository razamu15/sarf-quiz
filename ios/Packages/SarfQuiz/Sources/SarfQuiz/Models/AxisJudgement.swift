// One row of a parse card, judged.

/// One parse row, judged: what was picked, and whether it was exactly the set of
/// right chips. Picking one of two right chips is wrong.
///
///     doer   picked [p3fs]   wrong   the row wanted p3fs and p2ms
///
/// The right chips are the question's row; they are not repeated here.
///
/// Only grade() makes one.
///
/// Used by: GivenAnswer.parse, the answer sheet (each row's ✓ or ✕), the tips,
/// Results' miss cards, the saved answers' index (one stats row each).
public struct AxisJudgement: Hashable, Sendable, Codable {
    public let axis: ParseAxis

    // CHOICE: a list in the order shown, never a Set, so one answer always saves
    // the same bytes.
    /// The keys picked, in the order the row showed them.
    public let picked: [OptionKey]

    public let isCorrect: Bool

    init(axis: ParseAxis, picked: [OptionKey], isCorrect: Bool) {
        self.axis = axis
        self.picked = picked
        self.isCorrect = isCorrect
    }
}
