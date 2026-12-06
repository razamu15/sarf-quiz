// What one cell of a tip grid holds: a tip, no tip on purpose, or a tip for each pronoun.

import SarfCore

/// One cell of a row's grid, written out for a form and verb type.
///
///     Form IV · sālim · muḍāriʿ        tip(voiceBeforeTheLastLetter)
///     Form IX · sālim · māḍī           noTip
///     Form I · muḍāʿaf · māḍī          byPronoun: مَدَّ's five → voiceDoubledDamma, مَدَدْتُ's nine → voiceDammaThenKasra
///
/// A cell that is not written at all is a hole, and the lookup answers nil for
/// it; noTip is a cell written on purpose.
///
/// Used by: the grids under Tables/, every row's lookup, Tip.cell(for:).
enum TipCell: Hashable, Sendable {
    /// Every word of the cell gets this tip.
    case tip(Tip)

    /// No tip is worded for these words, so the row shows none.
    case noTip

    /// The pronoun decides, and all fourteen are named.
    case byPronoun(TipsByPronoun)

    /// The tip this cell gives a word in this pronoun slot, or nil when it gives
    /// none. A derived noun has no slot, and no row splits its cells by pronoun.
    ///
    /// Used by: Tip.answering(_:in:lookingUp:); the cell check's reports.
    func tip(for slot: PronounSlot?) -> Tip? {
        switch self {
        case .tip(let tip):
            return tip
        case .noTip:
            return nil
        case .byPronoun(let tips):
            guard let slot else {
                preconditionFailure("a cell split by pronoun was read for a word with no pronoun")
            }
            return tips.tip(for: slot)
        }
    }
}
