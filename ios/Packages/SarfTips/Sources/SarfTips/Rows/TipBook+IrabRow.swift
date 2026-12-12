// The Iʿrāb row's lookup.

import SarfCore
import SarfQuiz

extension TipBook {
    /// The cell a wrong Iʿrāb row lands on. The row takes several picks, so one
    /// answer can be several mistakes, and the first that fits picks the cell.
    ///
    ///     أُكْتِبَ, manṣūb picked           irabTwoTenses
    ///     تَرْمِينَ, marfūʿ alone picked     أَنْتِ or أَنْتُنَّ: irabMarfuAndMabniAlike
    ///     تَرْمِي, marfūʿ alone picked       هِيَ, or أَنْتِ without its nūn: irabMarfuAndDroppedNunAlike
    ///     نَصَرَ, majzūm picked             irabPastAndCommandMabni
    ///     يَكْتُبْنَ, marfūʿ picked           it was mabnī, picked marfūʿ
    ///     يَكْتُبُوا, marfūʿ picked          it was manṣūb, picked marfūʿ
    ///     يَنْسَى, marfūʿ alone picked      manṣūb was left out: irabSeveralRight
    ///
    /// Used by: cell(for:).
    func irabCell(for mistake: TipMistake) -> TipCell {
        if mistake.spellsAnotherTenseToo { return table(.irabTwoTenses) }
        let right = IrabState.allCases.filter { mistake.wasRight(.irabState($0)) }
        let wrong = IrabState.allCases.filter { mistake.wrongPicks.contains(.irabState($0)) }
        if right.contains(.raf) && right.contains(.mabni) { return table(.irabMarfuAndMabniAlike) }
        // يَنْسَى is marfūʿ and manṣūb too, but in one pronoun, and it has no yāʾ.
        if right.contains(.raf) && (right.contains(.nasb) || right.contains(.jazm)) && mistake.cardWordEndsInABareYa {
            return table(.irabMarfuAndDroppedNunAlike)
        }
        switch mistake.wordSpec.tense {
        case .madi, .amr: return table(.irabPastAndCommandMabni)
        case .mudari:     break
        case nil:         preconditionFailure("the Iʿrāb row is asked of a chart word, not a derived noun")
        }
        guard let was = right.first else { preconditionFailure("an Iʿrāb row has at least one right state") }
        // Mabnī picked for a present that takes iʿrāb says the most about the mistake, so it comes first.
        if wrong.contains(.mabni) { return irab.cell(was: was, picked: .mabni, in: .mudari) }
        if let picked = wrong.first { return irab.cell(was: was, picked: picked, in: .mudari) }
        return table(.irabSeveralRight)
    }
}
