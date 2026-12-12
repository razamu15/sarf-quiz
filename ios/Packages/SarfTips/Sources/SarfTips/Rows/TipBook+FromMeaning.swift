// Pick the verb from its meaning's lookup: what the word picked differs in from the word wanted.

import SarfCore
import SarfQuiz

extension TipBook {
    /// The cell a wrong word lands on, by the first thing it differs in: its particle,
    /// tense, voice, pronoun or form, the last three read from those rows' matrices.
    ///
    ///     لَمْ يَكْتُبْ picked for 'he will not write'     fromMeaningWillNot
    ///     يَكْتُبُ picked for 'he wrote'                  fromMeaningPastOrPresent
    ///     كُتِبَ picked for 'he wrote'                    the voice matrix
    ///     كَتَبَتْ picked for 'he wrote'                  the pronoun matrix
    ///     لَنْ يَكْتُبُوا picked for 'he will not write'    the pronoun matrix
    ///     كَاتَبَ picked for 'he wrote'                   the form matrix
    ///
    /// Used by: cell(for:).
    func fromMeaningCell(for mistake: TipMistake) -> TipCell {
        let picked = mistake.pickedWordSpec
        guard let wantedShape = mistake.wordSpec.shape, let pickedShape = picked.shape,
              let wantedSlot = mistake.wordSpec.slot, let pickedSlot = picked.slot else {
            preconditionFailure("Pick the verb from its meaning offers chart words, not derived nouns")
        }
        if wantedShape.mood != pickedShape.mood {
            if wantedShape.mood == .nasb { return table(.fromMeaningWillNot) }
            if wantedShape.mood == .jazm { return table(.fromMeaningDidNot) }
            // A meaning with no 'not' answered with one: the tip says what the particle picked means.
            if pickedShape.mood == .nasb { return table(.fromMeaningWillNot) }
            if pickedShape.mood == .jazm { return table(.fromMeaningDidNot) }
        }
        let tense = wantedShape.tense
        if tense != pickedShape.tense {
            return tense == .amr || pickedShape.tense == .amr
                ? table(.fromMeaningCommand) : table(.fromMeaningPastOrPresent)
        }
        if wantedShape.voice != pickedShape.voice {
            return voice.cell(was: wantedShape.voice, picked: pickedShape.voice, in: tense)
        }
        let grid = pronoun.grid(in: tense)
        let wantedLine = grid.line(of: wantedSlot), pickedLine = grid.line(of: pickedSlot)
        // Two pronouns on one line are written the same, so the words differ in form alone.
        if wantedLine != pickedLine { return pronoun.cell(was: wantedLine, picked: pickedLine, in: tense) }
        return form.cell(was: mistake.wordSpec.form, picked: picked.form, in: tense)
    }
}
