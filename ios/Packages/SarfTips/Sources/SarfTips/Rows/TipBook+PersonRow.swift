// The Person row's lookup.

import SarfCore
import SarfQuiz

extension TipBook {
    // CHOICE: with two persons right, the tip is for the first one left out, or the first one when neither was.
    /// The cell a wrong Person row lands on.
    ///
    ///     كَتَبْتُ, 2nd picked           personItWas.first
    ///     تَكْتُبُ, 3rd alone picked     هِيَ or أَنْتَ, and 2nd was left out: personItWas.second
    ///
    /// Used by: cell(for:).
    func personCell(for mistake: TipMistake) -> TipCell {
        if mistake.spellsAnotherTenseToo { return table(.personTwoTenses) }
        let right = GrammaticalPerson.allCases.filter { mistake.wasRight(.grammaticalPerson($0)) }
        switch right.first(where: { mistake.leftOut(.grammaticalPerson($0)) }) ?? right.first {
        case .first:  return table(.personItWasFirst)
        case .second: return table(.personItWasSecond)
        case .third:  return table(.personItWasThird)
        case nil:     preconditionFailure("a Person row has at least one right person")
        }
    }
}
