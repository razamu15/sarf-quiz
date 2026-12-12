// The Form row's lookup.

import SarfCore
import SarfQuiz

extension TipBook {
    /// The cell a wrong Form row lands on. The row takes one pick, so a miss is
    /// always a form that does not write the word.
    ///
    ///     يُكْتَبُ, II picked     I and IV are both right: formIAndIVWrittenTheSame
    ///     عَلَّمَ, IV picked      past, it was II, picked IV
    ///
    /// Used by: cell(for:).
    func formCell(for mistake: TipMistake) -> TipCell {
        // Only Forms I and IV ever write a word alike: the present majhūl, يُكْتَبُ.
        if mistake.severalRight { return table(.formIAndIVWrittenTheSame) }
        guard case .form(let picked)? = mistake.wrongPicks.first else {
            preconditionFailure("a wrong Form row picks a form that does not write the word")
        }
        return form.cell(was: mistake.wordSpec.form, picked: picked, in: mistake.wordSpec.tense)
    }
}
