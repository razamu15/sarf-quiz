// The design system's two words to set side by side, from the SarfQuiz pair a pick would have made.

import SarfQuiz

extension WhyCardWordPair {
    /// The pair as WhySideBySide draws it: the picked word on the left, the right word
    /// on the right, each with its differing letters.
    ///
    ///     يَكْتُبُوا [5] · يَكْتُبُونَ [5]
    ///
    /// Used by: QuizModel.rowExplanations(lexicon:conjugation:), for a missed row's Why?
    /// card; WelcomeExample.make(from:lexicon:conjugation:), for the welcome's third step.
    init(_ pair: PickedWordPair) {
        self.init(picked: pair.pickedWord, pickedLetters: pair.pickedWordDiffering,
                  right: pair.cardWord, rightLetters: pair.cardWordDiffering)
    }
}
