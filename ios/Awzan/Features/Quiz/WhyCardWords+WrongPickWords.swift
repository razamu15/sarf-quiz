// An Explain card's two columns of words, from what SarfQuiz says a wrong pick makes of the card's word.

import SarfQuiz

extension WhyCardWords {
    /// The pick's word, or the line saying why it has none, beside the card's word. The
    /// letters are coloured only where there are two words to compare.
    ///
    ///     manṣūb picked for يَكْتُبُ      لَنْ يَكْتُبَ [3]                       ·   يَكْتُبُ [3]
    ///     Form III picked for يُدَلَّى   يُدَالَى, not a form we list …          ·   يُدَلَّى
    ///     command picked for نَوَّلْنَ   there is no command for هُنَّ            ·   نَوَّلْنَ []
    ///
    /// Used by: QuizModel.rowExplanations(of:doerRowName:lexicon:conjugation:), for a missed row's Explain card.
    init(_ words: WrongPickWords) {
        func cardWord(differing letters: Set<Int>) -> WhyCardWord {
            WhyCardWord(particle: words.cardWordAfter?.arabic, word: words.cardWord, differingLetters: letters)
        }
        switch words.pickedWord {
        case .word(let pair, after: let particle):
            self.init(picked: .made(WhyCardWord(particle: particle?.arabic, word: pair.pickedWord,
                                                differingLetters: pair.pickedWordDiffering)),
                      right: cardWord(differing: pair.cardWordDiffering))
        case .asIfInUnlistedForm(let pair, _):
            self.init(picked: .wouldBe(WhyCardWord(particle: nil, word: pair.pickedWord,
                                                   differingLetters: pair.pickedWordDiffering),
                                       note: WhyCardNote(QuizCopy.notAListedForm)),
                      right: cardWord(differing: pair.cardWordDiffering))
        case .noWord(let reason):
            self.init(picked: .noWord(reason: QuizCopy.whyNoWord(reason)), right: cardWord(differing: []))
        }
    }
}
