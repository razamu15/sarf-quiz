// The doer row's written-the-same tips: several pronouns right on one spelling, by verb type and the pronouns that share it.

import SarfCore

extension Tip {
    /// تَكْتُبُ: هِيَ and أَنْتَ, in every muḍāriʿ.
    static let doerSameHiyaAnta = Tip(
        id: "doer-same-hiya-anta",
        english: "In the muḍāriʿ, هِيَ and أَنْتَ are written the same: the prefix تـ with no ending. Both are right.",
        arabicExample: "تَكْتُبُ")

    /// تَكْتُبَانِ: هُمَا (f) and both أَنْتُمَا, in every muḍāriʿ.
    static let doerSameHumaAntuma = Tip(
        id: "doer-same-huma-antuma",
        english: "In the muḍāriʿ, هُمَا (f) and أَنْتُمَا are written the same: the prefix تـ with the dual ending. "
            + "All three are right.",
        arabicExample: "تَكْتُبَانِ")

    /// كَتَبْتُمَا, اُكْتُبَا: أَنْتُمَا for two men and for two women.
    static let doerSameAntuma = Tip(
        id: "doer-same-antuma",
        english: "أَنْتُمَا is one word for two men or two women. Both are right.",
        arabicExample: "كَتَبْتُمَا · اُكْتُبَا")

    /// تَرْمِينَ: every marfūʿ أَنْتِ of a defective verb whose root ends in ي.
    static let doerSameAntiAntunnaInYai = Tip(
        id: "doer-same-anti-antunna-yai",
        english: "In a nāqiṣ verb whose root ends in ي, the marfūʿ أَنْتِ and أَنْتُنَّ are written the same. "
            + "Both are right.",
        arabicExample: "تَرْمِينَ")

    /// تُدْعَيْنَ, تُسَمِّينَ: a defective verb whose root ends in و, where the two meet only in some forms.
    static let doerSameAntiAntunna = Tip(
        id: "doer-same-anti-antunna",
        english: "Here أَنْتِ and أَنْتُنَّ are written the same: ـينَ is the أَنْتِ ending, and ي then ـنَ is the root's "
            + "last letter with the أَنْتُنَّ ending. Both are right.",
        arabicExample: "تُدْعَيْنَ")

    /// تَدْعُونَ: Form I, maʿrūf, marfūʿ, root ending in و.
    static let doerSameAntumAntunna = Tip(
        id: "doer-same-antum-antunna",
        english: "Here أَنْتُمْ and أَنْتُنَّ are written the same: ـونَ is the أَنْتُمْ ending, and و then ـنَ is the "
            + "root's last letter with the أَنْتُنَّ ending. Both are right.",
        arabicExample: "تَدْعُونَ")

    /// يَدْعُونَ: Form I, maʿrūf, marfūʿ, root ending in و.
    static let doerSameHumHunna = Tip(
        id: "doer-same-hum-hunna",
        english: "Here هُمْ and هُنَّ are written the same: ـونَ is the هُمْ ending, and و then ـنَ is the root's last "
            + "letter with the هُنَّ ending. Both are right.",
        arabicExample: "يَدْعُونَ")
}

// CHOICE: keyed on the set of right pronouns the row itself marked, so a tip can
// only say pronouns are written the same on a word where the engine wrote them so.
extension DoerTips {
    /// Several pronouns right on one spelling, some of them left out and nothing
    /// wrong picked: the cell for each verb type and each set of pronouns the
    /// engine writes alike within one tense. A set a verb type never writes alike
    /// has no cell. The two lafīf types have no engine, so no words, and no cells.
    ///
    ///     تَكْتُبُ      salim       [هِيَ, أَنْتَ]          doerSameHiyaAnta
    ///     تَرْمِينَ     naqisYa     [أَنْتِ, أَنْتُنَّ]      doerSameAntiAntunnaInYai
    ///     تَدْعُونَ     naqisWaw    [أَنْتُمْ, أَنْتُنَّ]     doerSameAntumAntunna
    ///     تَرْمِي      naqisYa     [هِيَ, أَنْتَ, أَنْتِ]   irabMarfuAndDroppedNunAlike
    ///
    /// Used by: writtenTheSameCell(for:on:).
    static let writtenTheSame: [VerbType: [Set<PronounSlot>: TipCell]] = [
        .salim: [
            [.p3fs, .p2ms]:        .tip(.doerSameHiyaAnta),
            [.p3fd, .p2md, .p2fd]: .tip(.doerSameHumaAntuma),
            [.p2md, .p2fd]:        .tip(.doerSameAntuma),
        ],
        .mahmuz: [
            [.p3fs, .p2ms]:        .tip(.doerSameHiyaAnta),
            [.p3fd, .p2md, .p2fd]: .tip(.doerSameHumaAntuma),
            [.p2md, .p2fd]:        .tip(.doerSameAntuma),
        ],
        .mudaaf: [
            [.p3fs, .p2ms]:        .tip(.doerSameHiyaAnta),
            [.p3fd, .p2md, .p2fd]: .tip(.doerSameHumaAntuma),
            [.p2md, .p2fd]:        .tip(.doerSameAntuma),
        ],
        .mithalWaw: [
            [.p3fs, .p2ms]:        .tip(.doerSameHiyaAnta),
            [.p3fd, .p2md, .p2fd]: .tip(.doerSameHumaAntuma),
            [.p2md, .p2fd]:        .tip(.doerSameAntuma),
        ],
        .mithalYa: [
            [.p3fs, .p2ms]:        .tip(.doerSameHiyaAnta),
            [.p3fd, .p2md, .p2fd]: .tip(.doerSameHumaAntuma),
            [.p2md, .p2fd]:        .tip(.doerSameAntuma),
        ],
        .ajwafWaw: [
            [.p3fs, .p2ms]:        .tip(.doerSameHiyaAnta),
            [.p3fd, .p2md, .p2fd]: .tip(.doerSameHumaAntuma),
            [.p2md, .p2fd]:        .tip(.doerSameAntuma),
        ],
        .ajwafYa: [
            [.p3fs, .p2ms]:        .tip(.doerSameHiyaAnta),
            [.p3fd, .p2md, .p2fd]: .tip(.doerSameHumaAntuma),
            [.p2md, .p2fd]:        .tip(.doerSameAntuma),
        ],
        .naqisWaw: [
            [.p3fs, .p2ms]:        .tip(.doerSameHiyaAnta),
            [.p3fd, .p2md, .p2fd]: .tip(.doerSameHumaAntuma),
            [.p2md, .p2fd]:        .tip(.doerSameAntuma),
            // Majhūl, and Forms II to X: تُدْعَيْنَ, تُسَمِّينَ.
            [.p2fs, .p2fp]:        .tip(.doerSameAntiAntunna),
            // Form I maʿrūf marfūʿ: تَدْعُونَ, يَدْعُونَ.
            [.p2mp, .p2fp]:        .tip(.doerSameAntumAntunna),
            [.p3mp, .p3fp]:        .tip(.doerSameHumHunna),
            // Forms II to X: تُسَمِّي, marfūʿ, and أَنْتِ manṣūb and majzūm.
            [.p3fs, .p2ms, .p2fs]: .tip(.irabMarfuAndDroppedNunAlike),
        ],
        .naqisYa: [
            [.p3fs, .p2ms]:        .tip(.doerSameHiyaAnta),
            [.p3fd, .p2md, .p2fd]: .tip(.doerSameHumaAntuma),
            [.p2md, .p2fd]:        .tip(.doerSameAntuma),
            [.p2fs, .p2fp]:        .tip(.doerSameAntiAntunnaInYai),
            // تَرْمِي, marfūʿ, and أَنْتِ manṣūb and majzūm.
            [.p3fs, .p2ms, .p2fs]: .tip(.irabMarfuAndDroppedNunAlike),
        ],
        .lafifMafruq: [:],
        .lafifMaqrun: [:],
    ]
}
