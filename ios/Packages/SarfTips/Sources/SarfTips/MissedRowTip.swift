// One missed row of an answer with the tip it gets, for the screens to show under the row's name.

import SarfQuiz

/// A tip and the row it answers: a parse row's axis, or a whole question's kind.
///
///     يَكْتُبَانِ answered majhūl    voice · voice-before-the-last-letter
///
/// A screen shows each under its row's name.
///
/// Used by: Tip.forEachMissedRow(of:).
public struct MissedRowTip: Hashable, Sendable {
    /// The row that was missed.
    public let category: JudgementCategory

    /// The tip it gets.
    public let tip: Tip
}
