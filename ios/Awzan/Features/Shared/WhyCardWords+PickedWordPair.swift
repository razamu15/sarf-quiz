// An Explain card's two words, from the SarfQuiz word pair alone.

import SarfQuiz

extension WhyCardWords {
    /// The pair as WhySideBySide draws it: the picked word on the left, the right word
    /// on the right, each with its differing letters and no particle.
    ///
    ///     يَكْتُبُوا [5] · يَكْتُبُونَ [5]
    ///
    /// Used by: WelcomeExample.make(from:lexicon:conjugation:), for the welcome's third step.
    init(_ pair: PickedWordPair) {
        self.init(picked: .made(WhyCardWord(particle: nil, word: pair.pickedWord,
                                            differingLetters: pair.pickedWordDiffering)),
                  right: WhyCardWord(particle: nil, word: pair.cardWord, differingLetters: pair.cardWordDiffering))
    }
}
