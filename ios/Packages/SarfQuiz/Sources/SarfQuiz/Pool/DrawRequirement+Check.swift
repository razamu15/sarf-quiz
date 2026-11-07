// Whether a drawn word has what a parse row needs of it.

import SarfCore

extension DrawRequirement {
    /// Whether the drawn word meets it. نَصَرَ meets oppositeVoiceExists: نُصِرَ
    /// exists. خَرَجَ does not.
    ///
    /// Used by: WordPool.draw.
    func isMet(by drawn: DrawnWord, conjugation: ConjugationService) -> Bool {
        let spec = drawn.conjugationSpec
        switch self {
        case .oppositeVoiceExists:
            let opposite: Voice
            switch spec.voice {
            case .malum:  opposite = .majhul
            case .majhul: opposite = .malum
            }
            // A command has no passive chart, so its opposite voice can't exist.
            guard let oppositeShape = ChartShape(tense: spec.tense, voice: opposite, mood: spec.mood) else {
                return false
            }
            let oppositeSpec = ConjugationSpec(root: spec.root, form: spec.form, shape: oppositeShape)
            return conjugation.conjugate(oppositeSpec, slot: drawn.slot) != nil

        case .anotherSlotIsSpeltDifferently:
            // A slot with no word is not spelt differently: it is not there.
            return spec.tense.slots.contains { slot in
                guard let word = conjugation.conjugate(spec, slot: slot) else { return false }
                return word != drawn.word
            }
        }
    }
}
