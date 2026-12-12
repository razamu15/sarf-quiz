// The Pronoun row's lookup.

import SarfCore
import SarfQuiz

extension TipBook {
    /// The cell a wrong Pronoun row lands on.
    ///
    ///     تَكَاتَبُوا, هُمْ alone          the word is past and command: pronounTwoTenses
    ///     يَكْتُبُونَ, هُنَّ               it was هُمْ, picked هُنَّ, whatever else was picked or left out
    ///     يَدْعُونَ, هُمْ alone            هُنَّ was left out: pronounWrittenTheSame
    ///     يَكْتُبُونَ, هُنَّ and أَنْتِ      wrong picks on two lines: noSinglePick of هُمْ
    ///
    /// Used by: cell(for:).
    func pronounCell(for mistake: TipMistake) -> TipCell {
        let word = mistake.wordSpec
        if mistake.spellsAnotherTenseToo { return table(.pronounTwoTenses) }
        guard let tense = word.tense, let ownSlot = word.slot else {
            preconditionFailure("the Pronoun row is asked of a chart word, and \(word.rootKey)'s is a derived noun")
        }
        let grid = pronoun.grid(in: tense)
        let ownLine = grid.line(of: ownSlot)
        let wrongLines = Set(PronounSlot.allCases.filter { mistake.wrongPicks.contains(.pronounSlot($0)) }.map(grid.line(of:)))
        if wrongLines.count == 1, let wrongLine = wrongLines.first {
            return pronoun.cell(was: ownLine, picked: wrongLine, in: tense)
        }
        if mistake.severalRight {
            let spelling = PronounSlot.allCases.filter { mistake.wasRight(.pronounSlot($0)) }.map(\.rawValue)
                .joined(separator: "+")
            // Pronouns no one has written a tip for together give none.
            return pronounsWrittenTheSame[word.verbType.rawValue]?[spelling] ?? .noTip(.notWritten)
        }
        return pronoun.cellWithNoSinglePick(was: ownLine, in: tense)
    }
}
