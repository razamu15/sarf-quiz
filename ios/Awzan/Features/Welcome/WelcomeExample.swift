// What the welcome screen's three steps show: a word, its facts as the parse card names them, and a wrong pick beside it as the Explain card shows it.

import SarfCore
import SarfQuiz

/// The welcome screen's example, ready to draw: the word, its four facts by the
/// parse card's own chip labels, and the Gender row's wrong pick beside its right chip
/// as the Explain card sets them.
///
///     word       كَتَبُوا
///     facts      past · masculine · 3rd · plural
///     picked     feminine مُؤَنَّث    كَتَبْنَ
///     right      masculine مُذَكَّر   كَتَبُوا
///
/// Used by: WelcomeModel (makes it), the welcome screen's steps; WelcomeModelTests.
struct WelcomeExample: Equatable {
    /// The word, as the conjugation service makes it; nil when the lexicon has no
    /// such word, and then the first step shows none.
    let word: String?
    /// The word's tense, gender, person and number, as the parse card's chips label them.
    let factLabels: [String]
    /// The Gender chip the example picks, as the Explain card labels it: feminine.
    let pickedLabel: ChipLabel
    /// The Gender chip that is right, as the Explain card labels it: masculine.
    let rightLabel: ChipLabel
    /// The word the pick would have made beside the example's word; nil when either
    /// can't be made, and then the columns hold their labels alone.
    let words: WhyCardWords?

    /// The example drawn from a word of the SarfQuiz glossary.
    ///
    /// Used by: AppModel.makeWelcomeModel(); WelcomeModelTests.
    @MainActor static func make(from example: GenderPickExample, lexicon: LexiconService,
                                conjugation: ConjugationService) -> WelcomeExample {
        let root = lexicon.root(forKey: example.rootKey)
        return WelcomeExample(
            word: root.flatMap { example.word(root: $0, conjugation: conjugation) },
            factLabels: example.factKeys.map { key in
                guard let label = QuizModel.chipLabel(key).english else {
                    preconditionFailure("the \(key) chip has no English label")
                }
                return label
            },
            pickedLabel: QuizModel.chipLabel(.grammaticalGender(example.genderPicked)),
            rightLabel: QuizModel.chipLabel(.grammaticalGender(example.gender)),
            words: root.flatMap { example.pickedWordPair(root: $0, conjugation: conjugation) }.map { WhyCardWords($0) })
    }
}
