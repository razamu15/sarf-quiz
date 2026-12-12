// The tip the app's welcome screen shows with its example word.

import SarfCore
import SarfQuiz

extension IntroductionExample {
    /// The tip the Iʿrāb row gives when `irabStatePicked` is picked for `irabState`
    /// on the example's word. Nil when that cell of the book has none.
    ///
    ///     يَكْتُبُونَ, manṣūb picked for marfūʿ   →   irab-nun-kept-or-dropped
    ///
    /// Used by: the app's welcome screen (WelcomeExample), for its third step.
    public func irabTip(root: Root) -> Tip? {
        let word = WordSpec(root: root, form: form, position: .chartCell(shape: shape, slot: slot))
        let cell = TipBook.bundled.irab.cell(was: irabState, picked: irabStatePicked, in: shape.tense)
        return TipBook.bundled.tip(in: cell, for: word)
    }
}
