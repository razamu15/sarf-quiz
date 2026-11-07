// Drawing one real chart cell from a pool at random, meeting what the live parse rows need.

import SarfCore

extension WordPool {
    /// One real chart cell at random that meets every requirement, or nil when
    /// 80 tries find none. A try picks a verb, then a chart, then a slot.
    ///
    ///     first-open plan, meeting [.anotherSlotIsSpeltDifferently]   →   تَنْصُرُ, نصر I, present, 3fs
    ///
    /// A try misses when the cell has no word (the majhūl of خَرَجَ) or when it
    /// fails a requirement. So nil usually means the pool can't give such a
    /// word, though a narrow pool can also miss 80 times by chance.
    ///
    /// Used by: the produce, from-meaning and parse builders; the quiz run, when
    /// it draws again.
    func draw(meeting requirements: [DrawRequirement], using random: inout some RandomSource) -> DrawnWord? {
        for _ in 0..<80 {
            // A pool with no verbs or no charts has nothing to draw.
            guard let verb = candidates.randomElement(using: &random),
                  let shape = charts.randomElement(using: &random),
                  let slot = shape.tense.slots.randomElement(using: &random)
            else { return nil }
            let spec = ConjugationSpec(root: verb.root, form: verb.form, shape: shape)
            guard let word = conjugation.conjugate(spec, slot: slot) else { continue }
            let drawn = DrawnWord(conjugationSpec: spec, slot: slot, word: word)
            guard requirements.allSatisfy({ $0.isMet(by: drawn, conjugation: conjugation) }) else { continue }
            return drawn
        }
        return nil
    }
}
