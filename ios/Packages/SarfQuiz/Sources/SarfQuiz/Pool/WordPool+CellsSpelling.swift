// The readings a drawn word has in its pool: every cell of the pool's charts that spells it.

import SarfCore

extension WordPool {
    // CHOICE: only the pool's charts count, so a majzūm reading is no answer in a quiz
    // of marfūʿ and manṣūb.
    /// Every cell of the pool's charts that spells the drawn word, in the verb and
    /// form it was drawn from, in chart order and then pronoun order. The drawn
    /// cell is one of them.
    ///
    ///     تَنْصُرُ                          marfūʿ · 3fs,  marfūʿ · 2ms
    ///     تُحَلَّيْنَ, whichever it was drawn as   marfūʿ · 2fs,  marfūʿ · 2fp,  manṣūb · 2fp,  majzūm · 2fp
    ///     تَكَاتَبُوا, past and command         past · 3mp,  command · 2mp
    ///
    /// Used by: the parse card's Tense, Iʿrāb, Voice, doer, Gender, Person and Number rows.
    func cells(spelling drawn: DrawnWord) -> [ChartCell] {
        let spec = drawn.conjugationSpec
        let cells = conjugation.cells(spelling: drawn.word, of: spec.root, in: spec.form, charts: charts)
        precondition(cells.contains(ChartCell(shape: spec.shape, slot: drawn.slot)),
                     "\(drawn.word) was asked about in a pool that does not hold the cell it was drawn from")
        return cells
    }
}
