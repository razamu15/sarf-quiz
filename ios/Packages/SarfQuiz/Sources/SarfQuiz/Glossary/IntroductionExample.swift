// The one word the app's welcome screen walks through: يَكْتُبُونَ, and where it sits.

import SarfCore

/// A word that shows how a question goes: its root, form and place in its chart, its
/// state on the parse card's Iʿrāb row, and a wrong state picked there. The words are
/// made by the conjugation service, and the row's tip comes from SarfTips.
///
///     yaktubuna   كتب · Form I · present maʿrūf marfūʿ · they (m, 3+)   →   يَكْتُبُونَ
///                 manṣūb picked for marfūʿ   →   يَكْتُبُوا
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

    /// يَكْتُبُونَ, "they write": its nūn shows it is marfūʿ.
    public static let yaktubuna = IntroductionExample(
        rootKey: "كتب", form: .i, shape: .mudariMalumRaf, slot: .p3mp, irabState: .raf, irabStatePicked: .nasb)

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
