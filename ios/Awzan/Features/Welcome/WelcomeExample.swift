// What the welcome screen's three steps show: a word, its facts as the parse card names them, and the tip the quiz gives.

import SarfCore
import SarfQuiz

/// The welcome screen's example, ready to draw: the word, its three facts by the
/// parse card's own chip labels, and the Iʿrāb row's tip as the answer sheet shows it.
///
///     word     يَكْتُبُونَ
///     facts    present · marfūʿ · they (m, 3+)
///     tip      The nūn at the end means marfūʿ. …   يَكْتُبُونَ · لَنْ يَكْتُبُوا
///
/// Used by: WelcomeModel (makes it), the welcome screen's steps; WelcomeModelTests.
struct WelcomeExample: Equatable {
    /// The word, as the conjugation service makes it; nil when the lexicon has no
    /// such word, and then the first step shows none.
    let word: String?
    /// The word's tense, iʿrāb and doer, as the parse card's chips label them.
    let factLabels: [String]
    /// The Iʿrāb row's tip for the word, as the answer sheet draws it.
    let tip: TipLine

    /// The example drawn from a word of the SarfQuiz glossary.
    ///
    /// Used by: AppModel.makeWelcomeModel(); WelcomeModelTests.
    static func make(from example: IntroductionExample, lexicon: LexiconService,
                     conjugation: ConjugationService) -> WelcomeExample {
        let word = lexicon.root(forKey: example.rootKey).flatMap { root in
            conjugation.conjugate(ConjugationSpec(root: root, form: example.form, shape: example.shape),
                                  slot: example.slot)
        }
        return WelcomeExample(
            word: word,
            // The labels the parse card's tense, Iʿrāb and doer chips carry.
            factLabels: [example.shape.tense.translation, example.irabState.term.english, example.slot.term.english],
            tip: QuizCopy.tipLine(example.irabTip))
    }
}
