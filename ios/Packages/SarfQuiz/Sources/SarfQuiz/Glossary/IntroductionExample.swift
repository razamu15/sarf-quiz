// The one word the app's welcome screen walks through: يَكْتُبُونَ, where it sits, and the tip its Iʿrāb row gives.

import SarfCore

// CHOICE: the tip is named here, beside the word, and a test checks that the Iʿrāb
// row's own lookup gives this tip for this word, so the two can't drift apart.
/// A word that shows how a question goes: its root, form and place in its chart, its
/// state on the parse card's Iʿrāb row, a wrong state picked there, and the tip that
/// row gives for that pick. The words are made by the conjugation service.
///
///     yaktubuna   كتب · Form I · present maʿrūf marfūʿ · they (m, 3+)   →   يَكْتُبُونَ
///                 manṣūb picked for marfūʿ   →   يَكْتُبُوا, irab-nun-kept-or-dropped
///
/// Used by: the app's welcome screen, for its three steps; IntroductionExampleTests.
public struct IntroductionExample: Sendable {
    /// The root, as the lexicon keys it: `كتب`.
    public let rootKey: String
    public let form: VerbForm
    /// The chart the word is in: present maʿrūf marfūʿ.
    public let shape: ChartShape
    /// The word's row in its chart: they (m, 3+).
    public let slot: PronounSlot
    /// The word's state as the parse card's Iʿrāb row asks it: marfūʿ.
    public let irabState: IrabState
    /// The wrong state the example picks on the Iʿrāb row: manṣūb.
    public let irabStatePicked: IrabState
    /// The tip the Iʿrāb row gives when `irabStatePicked` is picked for `irabState`.
    public let irabTip: Tip

    /// يَكْتُبُونَ, "they write": its nūn shows it is marfūʿ.
    public static let yaktubuna = IntroductionExample(
        rootKey: "كتب", form: .i, shape: .mudariMalumRaf, slot: .p3mp, irabState: .raf, irabStatePicked: .nasb,
        irabTip: .irabNunKeptOrDropped)

    /// The example's word: يَكْتُبُونَ. Nil when the conjugation service makes none.
    ///
    /// Used by: the app's welcome screen, for its first step; pickedWordPair(root:conjugation:);
    /// IntroductionExampleTests.
    public func word(root: Root, conjugation: ConjugationService) -> String? {
        precondition(root.key == rootKey, "the root \(root.key) is not the example's, \(rootKey)")
        return conjugation.conjugate(ConjugationSpec(root: root, form: form, shape: shape), slot: slot)
    }

    /// The word `irabStatePicked` would have made beside the example's word, with the
    /// letters that differ, made as the Quiz screen's Explain card makes its pair:
    /// يَكْتُبُوا beside يَكْتُبُونَ, both without a particle. Nil when either word can't be made.
    ///
    /// Used by: the app's welcome screen, for its third step; IntroductionExampleTests.
    public func pickedWordPair(root: Root, conjugation: ConjugationService) -> PickedWordPair? {
        guard let word = word(root: root, conjugation: conjugation) else { return nil }
        let pickedWord = PickedWord.picking(.irabState(irabStatePicked), inPlaceOf: word, form: form, shape: shape,
                                            slot: slot, root: root, conjugation: conjugation)
        switch pickedWord {
        case .word(let pair, after: _):   return pair
        case .asIfInUnlistedForm, .noWord: return nil
        }
    }
}
