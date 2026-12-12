// The Tense row's lookup.

import SarfCore
import SarfQuiz

extension TipBook {
    /// The cell a wrong Tense row lands on. The row takes one pick, so when two
    /// tenses were right the third was picked.
    ///
    ///     تَعَلَّمُوا, present picked     past and command are both right: tenseMadiAndAmrAlike
    ///     أُكْتِبَ, command picked       past and present are both right: tenseMadiAndMudariAlike
    ///     تَعَلَّمَ, present picked       it was past, picked present
    ///
    /// Used by: cell(for:).
    func tenseCell(for mistake: TipMistake) -> TipCell {
        guard case .tense(let picked)? = mistake.wrongPicks.first, let was = mistake.wordSpec.tense else {
            preconditionFailure("a wrong Tense row picks a tense that does not spell the word")
        }
        if mistake.severalRight {
            switch picked {
            case .mudari: return table(.tenseMadiAndAmrAlike)
            case .amr:    return table(.tenseMadiAndMudariAlike)
            case .madi:   preconditionFailure("no word is a present and a command alike")
            }
        }
        return tense.cell(was: was, picked: picked, in: nil)
    }
}
