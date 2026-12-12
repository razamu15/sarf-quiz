// The Form row's lookup.

import SarfCore
import SarfQuiz

extension TipBook {
    /// The cell a wrong Form row lands on. The row takes one pick, so a miss is
    /// always a form that does not write the word.
    ///
    ///     يُكْتَبُ, II picked     I and IV are both right: formIAndIVWrittenTheSame
    ///     آخَذَ, II picked       III and IV are both right: formIIIAndIVWrittenTheSame
    ///     عَلَّمَ, IV picked      past, it was II, picked IV
    ///
    /// Used by: cell(for:).
    func formCell(for mistake: TipMistake) -> TipCell {
        // Form IV is always one of the two: the only others written alike are يُكْتَبُ's I and آخَذَ's III.
        if mistake.severalRight {
            return mistake.wasRight(.form(.i)) ? table(.formIAndIVWrittenTheSame) : table(.formIIIAndIVWrittenTheSame)
        }
        guard case .form(let picked)? = mistake.wrongPicks.first else {
            preconditionFailure("a wrong Form row picks a form that does not write the word")
        }
        return form.cell(was: mistake.wordSpec.form, picked: picked, in: mistake.wordSpec.tense)
    }
}
