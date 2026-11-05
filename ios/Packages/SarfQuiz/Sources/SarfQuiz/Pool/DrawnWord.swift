// One chart cell drawn from a pool: where it is, and the word the engine wrote there.

import SarfCore

// CHOICE: the drawn word keeps its whole conjugation spec, root included, so a
// builder can conjugate the same cell in another voice or mood without a lookup.
/// One real chart cell, drawn at random: the chart, the pronoun slot and the
/// word.
///
///     نصر · Form I · present active marfūʿ · 3fs   →   تَنْصُرُ
///
/// Used by: the draw (makes it), the produce, from-meaning and parse builders,
/// the draw requirements.
public struct DrawnWord: Hashable, Sendable {
    /// The root, its form and the chart.
    public let conjugationSpec: ConjugationSpec
    public let slot: PronounSlot
    /// The word exactly as the engine wrote it.
    public let word: String

    /// The cell as keys, for the question made from it.
    ///
    /// Used by: the produce, from-meaning and parse builders (`Question.wordSpec`).
    public var wordSpec: WordSpec {
        WordSpec(root: conjugationSpec.root, form: conjugationSpec.form,
                 position: .chartCell(shape: conjugationSpec.shape, slot: slot))
    }
}
