// The Gender row's lookup.

import SarfCore
import SarfQuiz

extension TipBook {
    /// The cell a wrong Gender row lands on.
    ///
    ///     كَتَبَتْ, masculine picked          genderItWas.feminine
    ///     تَكْتُبُ, feminine alone picked      هِيَ or أَنْتَ: genderBothRight
    ///
    /// Used by: cell(for:).
    func genderCell(for mistake: TipMistake) -> TipCell {
        if mistake.spellsAnotherTenseToo { return table(.genderTwoTenses) }
        if mistake.severalRight { return table(.genderBothRight) }
        return mistake.wasRight(.grammaticalGender(.masculine))
            ? table(.genderItWasMasculine) : table(.genderItWasFeminine)
    }
}
