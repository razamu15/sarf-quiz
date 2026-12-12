// The Number row's lookup.

import SarfCore
import SarfQuiz

extension TipBook {
    /// The cell a wrong Number row lands on.
    ///
    ///     كَتَبَا, singular picked         numberItWas.dual
    ///     تَرْمِينَ, plural alone picked    أَنْتِ or أَنْتُنَّ: numberSingularAndPluralAlike
    ///
    /// Used by: cell(for:).
    func numberCell(for mistake: TipMistake) -> TipCell {
        if mistake.spellsAnotherTenseToo { return table(.numberTwoTenses) }
        // Within one tense no other two numbers share a spelling.
        if mistake.severalRight { return table(.numberSingularAndPluralAlike) }
        switch GrammaticalNumber.allCases.first(where: { mistake.wasRight(.grammaticalNumber($0)) }) {
        case .singular: return table(.numberItWasSingular)
        case .dual:     return table(.numberItWasDual)
        case .plural:   return table(.numberItWasPlural)
        case nil:       preconditionFailure("a Number row has a right number")
        }
    }
}
