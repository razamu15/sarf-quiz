// Every word the engine makes for the lexicon, one chart cell at a time, for the tip grids' cell check.

import SarfCore
@testable import SarfQuiz

/// One chart cell of one root in one form, and the word the engine writes in it.
///
///     كتب · Form IV · muḍāriʿ majhūl naṣb · 1s   →   أُكْتَبَ
///
/// Used by: TipGridTests, VoiceTipReport.
struct ChartWord {
    let root: Root
    let form: VerbForm
    let shape: ChartShape
    let slot: PronounSlot
    let spelling: String

    /// The word as the quiz names it.
    var wordSpec: WordSpec { WordSpec(root: root, form: form, position: .chartCell(shape: shape, slot: slot)) }

    /// The word the engine writes in another chart of the same root, form and
    /// pronoun, or nil when it writes none there.
    ///
    /// Used by: VoiceTipReport, for the samples' two voices.
    func spelling(in other: ChartShape, using conjugation: ConjugationService) -> String? {
        conjugation.conjugate(ConjugationSpec(root: root, form: form, shape: other), slot: slot)
    }

    /// Every word of every chart of every root's recorded forms, in lexicon order.
    /// A cell the engine leaves empty is skipped: Form IX, and lafīf, have none.
    ///
    /// Used by: TipGridTests, VoiceTipReport.
    static func everyOne(in lexicon: LexiconService, using conjugation: ConjugationService) -> [ChartWord] {
        var words: [ChartWord] = []
        for root in lexicon.roots {
            for form in root.recordedForms {
                for shape in ChartShape.all {
                    let spec = ConjugationSpec(root: root, form: form, shape: shape)
                    for slot in shape.tense.slots {
                        guard let spelling = conjugation.conjugate(spec, slot: slot) else { continue }
                        words.append(ChartWord(root: root, form: form, shape: shape, slot: slot, spelling: spelling))
                    }
                }
            }
        }
        return words
    }
}
