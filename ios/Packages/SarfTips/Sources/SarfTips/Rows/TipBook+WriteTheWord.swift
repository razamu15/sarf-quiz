// Write the word's lookup: where the typed word goes wrong picks the table.

import SarfCore
import SarfQuiz

extension TipBook {
    /// The cell a typed word lands on.
    ///
    ///     يَكْتُبَ typed for يَكْتُبُ     the end is wrong: endingInMarfu
    ///     يُكْتِبُ typed for يَكْتُبُ     a vowel before it is wrong: vowelsInMudariMaruf
    ///     يَكْتُبُ typed for يُكَاتِبُ     the letters are wrong: lettersByForm
    ///
    /// Used by: cell(for:).
    func produceCell(for mistake: TipMistake) -> TipCell {
        guard let shape = mistake.wordSpec.shape else {
            preconditionFailure("Write the word is asked of a chart word, and \(mistake.wordSpec.rootKey)'s is a derived noun")
        }
        if mistake.divergesAtLastLetter || mistake.otherLettersAtTheEnd {
            switch (shape.tense, shape.mood) {
            case (.madi, _):       return table(.endingInMadi)
            case (.amr, _):        return table(.endingInAmr)
            case (.mudari, .raf):  return table(.endingInMarfu)
            case (.mudari, .nasb): return table(.endingInMansub)
            case (.mudari, .jazm): return table(.endingInMajzum)
            case (.mudari, nil):   preconditionFailure("a present chart has a mood")
            }
        }
        if mistake.sameLettersOtherVowels {
            switch (shape.tense, shape.voice) {
            case (.madi, .malum):    return table(.vowelsInMadiMaruf)
            case (.madi, .majhul):   return table(.vowelsInMadiMajhul)
            case (.mudari, .malum):  return table(.vowelsInMudariMaruf)
            case (.mudari, .majhul): return table(.vowelsInMudariMajhul)
            case (.amr, _):          return table(.vowelsInAmr)
            }
        }
        // A shadda left off is other vowels, not other letters.
        return table(.lettersByForm)
    }
}
