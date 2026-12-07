// The one word the app's welcome screen walks through: يَكْتُبُونَ, where it sits, and the tip its Iʿrāb row gives.

import SarfCore

// CHOICE: the tip is named here, beside the word, and a test checks that the Iʿrāb
// row's own lookup gives this tip for this word, so the two can't drift apart.
/// A word that shows how a question goes: its root, form and place in its chart, its
/// state on the parse card's Iʿrāb row, and the tip that row gives when that state is
/// mixed up. The word itself is made by the conjugation service.
///
///     yaktubuna   كتب · Form I · present maʿrūf marfūʿ · they (m, 3+)   →   يَكْتُبُونَ
///                 manṣūb picked for marfūʿ   →   irab-nun-kept-or-dropped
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
    /// The tip the Iʿrāb row gives when the word's state is mixed up with another.
    public let irabTip: Tip

    /// يَكْتُبُونَ, "they write": its nūn shows it is marfūʿ.
    public static let yaktubuna = IntroductionExample(
        rootKey: "كتب", form: .i, shape: .mudariMalumRaf, slot: .p3mp, irabState: .raf,
        irabTip: .irabNunKeptOrDropped)
}
