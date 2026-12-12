// The Voice row's lookup.

import SarfCore
import SarfQuiz

extension TipBook {
    /// The cell a wrong Voice row lands on.
    ///
    ///     أُكْتِبَ, one voice picked     past majhūl and present maʿrūf: voiceTwoTenses
    ///     بِعْتُ, one voice picked       both voices: voiceWrittenTheSame
    ///     اُكْتُبْ, majhūl picked         voiceOfAnAmr
    ///     يُكْتِبُ, majhūl picked        present, it was maʿrūf, picked majhūl
    ///
    /// Used by: cell(for:).
    func voiceCell(for mistake: TipMistake) -> TipCell {
        let word = mistake.wordSpec
        if mistake.spellsAnotherTenseToo { return table(.voiceTwoTenses) }
        if mistake.severalRight { return table(.voiceWrittenTheSame) }
        guard case .voice(let picked)? = mistake.wrongPicks.first, let was = word.voice else {
            preconditionFailure("a wrong Voice row with one right voice picks the other")
        }
        // A command has one voice, so it has no grid.
        if word.tense == .amr { return table(.voiceOfAnAmr) }
        return voice.cell(was: was, picked: picked, in: word.tense)
    }
}
