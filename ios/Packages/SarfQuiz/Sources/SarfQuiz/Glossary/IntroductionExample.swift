// A present word and a wrong iʿrāb state picked on it: يَكْتُبُونَ, whose tip SarfTips looks up.

import SarfCore

// FUTURE FIX, the unused iʿrāb example: no screen shows this word or its tip. Remove it
// together with SarfTips' IntroductionExample.irabTip(root:) and that function's test.
/// A word's root, form and place in its chart, its state on the parse card's Iʿrāb row,
/// and a wrong state picked there.
///
///     yaktubuna   كتب · Form I · present maʿrūf marfūʿ · they (m, 3+)   →   يَكْتُبُونَ
///                 manṣūb picked for marfūʿ
///
/// Used by: SarfTips' irabTip(root:) and its test.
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
}
