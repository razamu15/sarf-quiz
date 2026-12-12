// One chart cell of a verb, as a place: which chart, and which pronoun.

import SarfCore

/// One cell of a verb's charts: the chart and the pronoun slot. The verb itself
/// is not here; whoever holds the cell knows it.
///
///     تَرْمِي, from رمي I   present active marfūʿ · 3fs, and present active manṣūb · 2fs, and two others
///
/// Used by: ConjugationService.cells(spelling:of:in:charts:) and WordPool.cells(spelling:),
/// which list them; the parse card's rows, which read the tense, voice, iʿrāb and
/// pronoun of each; RightChipPlace, which holds a right chip's.
public struct ChartCell: Hashable, Sendable {
    public let shape: ChartShape
    public let slot: PronounSlot

    public init(shape: ChartShape, slot: PronounSlot) {
        self.shape = shape
        self.slot = slot
    }

    /// The iʿrāb of the word in this cell: its chart's mood, or mabnī for a māḍī,
    /// an amr and a muḍāriʿ of nūn al-niswa.
    ///
    ///     يَنْصُرَ, present manṣūb · 3ms    nasb
    ///     يَنْصُرْنَ, present manṣūb · 3fp   mabni
    ///
    /// Used by: the parse card's Iʿrāb row; Answer.partlyFoundRow(in:root:conjugation:).
    public var irabState: IrabState {
        switch (shape.tense, slot.mudariEndingClass) {
        case (.madi, _), (.amr, _), (.mudari, .mabni):
            return .mabni
        case (.mudari, .murab):
            guard let mood = shape.mood else { preconditionFailure("a muḍāriʿ chart always has a mood") }
            return IrabState(mood)
        }
    }
}
