// What the welcome screen's three steps show: a word, its facts as the parse card names them, and a wrong pick beside it as the Explain card shows it.

import SarfCore
import SarfQuiz

/// The welcome screen's example, ready to draw: the word, its three facts by the
/// parse card's own chip labels, and the Iʿrāb row's wrong pick beside its right state
/// as the Explain card sets them.
///
///     word       يَكْتُبُونَ
///     facts      present · marfūʿ · they (m, 3+)
///     picked     manṣūb مَنْصُوب   يَكْتُبُوا
///     right      marfūʿ مَرْفُوع    يَكْتُبُونَ
///
/// Used by: WelcomeModel (makes it), the welcome screen's steps; WelcomeModelTests.
struct WelcomeExample: Equatable {
    /// The word, as the conjugation service makes it; nil when the lexicon has no
    /// such word, and then the first step shows none.
    let word: String?
    /// The word's tense, iʿrāb and doer, as the parse card's chips label them.
    let factLabels: [String]
    /// The Iʿrāb chip the example picks, as the Explain card labels it: manṣūb.
    let pickedLabel: ChipLabel
    /// The Iʿrāb chip that is right, as the Explain card labels it: marfūʿ.
    let rightLabel: ChipLabel
    /// The word the pick would have made beside the example's word; nil when either
    /// can't be made, and then the columns hold their labels alone.
    let words: WhyCardWords?

    /// The example drawn from a word of the SarfQuiz glossary.
    ///
    /// Used by: AppModel.makeWelcomeModel(); WelcomeModelTests.
    @MainActor static func make(from example: IntroductionExample, lexicon: LexiconService,
                                conjugation: ConjugationService) -> WelcomeExample {
        let root = lexicon.root(forKey: example.rootKey)
        return WelcomeExample(
            word: root.flatMap { example.word(root: $0, conjugation: conjugation) },
            // The labels the parse card's tense, Iʿrāb and doer chips carry.
            factLabels: [example.shape.tense.translation, example.irabState.term.englishWithNote, example.slot.term.english],
            pickedLabel: QuizModel.chipLabel(.irabState(example.irabStatePicked)),
            rightLabel: QuizModel.chipLabel(.irabState(example.irabState)),
            words: root.flatMap { example.pickedWordPair(root: $0, conjugation: conjugation) }.map { WhyCardWords($0) })
    }
}
