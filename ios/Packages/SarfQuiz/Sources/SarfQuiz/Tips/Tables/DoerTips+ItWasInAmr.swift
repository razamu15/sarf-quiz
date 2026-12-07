// The doer row's grid for an amr: the pronoun it was, by verb type, each cell naming that pronoun's ending.

import SarfCore

extension Tip {
    /// أَنْتَ in the amr: اُكْتُبْ.
    static let doerAmrAnta = Tip(
        id: "doer-amr-anta",
        english: "An amr with no ending is أَنْتَ.",
        arabicExample: "اُكْتُبْ")

    /// أَنْتُمَا in the amr, for two men and for two women: اُكْتُبَا.
    static let doerAmrAntuma = Tip(
        id: "doer-amr-antuma",
        english: "The ending ـَا is أَنْتُمَا, for two men or two women.",
        arabicExample: "اُكْتُبَا")

    /// أَنْتُمَا in a nāqiṣ amr, one fatḥa from أَنْتُمْ: اُدْعُوَا, اُدْعُوا.
    static let doerAmrAntumaDefective = Tip(
        id: "doer-amr-antuma-defective",
        english: "In a nāqiṣ verb, أَنْتُمَا has a و or ي with a fatḥa before the ending ـَا.",
        arabicExample: "اُدْعُوَا · اُدْعُوا")

    /// أَنْتُمْ in the amr: اُكْتُبُوا.
    static let doerAmrAntum = Tip(
        id: "doer-amr-antum",
        english: "The ending ـوا is أَنْتُمْ.",
        arabicExample: "اُكْتُبُوا")

    /// أَنْتِ in the amr: اُكْتُبِي.
    static let doerAmrAnti = Tip(
        id: "doer-amr-anti",
        english: "The ending ـي is أَنْتِ.",
        arabicExample: "اُكْتُبِي")

    /// أَنْتُنَّ in the amr: اُكْتُبْنَ.
    static let doerAmrAntunna = Tip(
        id: "doer-amr-antunna",
        english: "The ending ـْنَ is أَنْتُنَّ.",
        arabicExample: "اُكْتُبْنَ")

    /// أَنْتُنَّ in a defective amr: اُدْعُونَ, اِرْمِينَ.
    static let doerAmrAntunnaDefective = Tip(
        id: "doer-amr-antunna-defective",
        english: "In a nāqiṣ verb, أَنْتُنَّ ends in the root's last letter as و or ي, then ـنَ.",
        arabicExample: "اُدْعُونَ · اِرْمِينَ")
}

// CHOICE: a dictionary written out in full, as the Voice grids are; a missing cell
// compiles, and the cell check in DoerTipGridTests fails on it.
extension DoerTips {
    /// The pronoun it was, in an amr: the cell for each of its six pronouns and
    /// each verb type. The two lafīf types have no engine, so no words, and
    /// their cells are none.
    ///
    ///     اُكْتُبِي, it was أَنْتِ       doerAmrAnti
    ///     اُدْعُونَ, it was أَنْتُنَّ     doerAmrAntunnaDefective
    ///
    /// Used by: itWasCell(_:on:).
    static let itWasInAmr: [PronounSlot: [VerbType: TipCell]] = [
        // أَنْتَ: اُكْتُبْ · اُدْعُ
        .p2ms: [
            .salim:       .tip(.doerAmrAnta),
            .mahmuz:      .tip(.doerAmrAnta),
            .mudaaf:      .tip(.doerAmrAnta),
            .mithalWaw:   .tip(.doerAmrAnta),
            .mithalYa:    .tip(.doerAmrAnta),
            .ajwafWaw:    .tip(.doerAmrAnta),
            .ajwafYa:     .tip(.doerAmrAnta),
            .naqisWaw:    .tip(.doerAmrAnta),
            .naqisYa:     .tip(.doerAmrAnta),
            .lafifMafruq: .noTip,
            .lafifMaqrun: .noTip,
        ],
        // أَنْتُمَا (m): اُكْتُبَا
        .p2md: [
            .salim:       .tip(.doerAmrAntuma),
            .mahmuz:      .tip(.doerAmrAntuma),
            .mudaaf:      .tip(.doerAmrAntuma),
            .mithalWaw:   .tip(.doerAmrAntuma),
            .mithalYa:    .tip(.doerAmrAntuma),
            .ajwafWaw:    .tip(.doerAmrAntuma),
            .ajwafYa:     .tip(.doerAmrAntuma),
            .naqisWaw:    .tip(.doerAmrAntumaDefective),
            .naqisYa:     .tip(.doerAmrAntumaDefective),
            .lafifMafruq: .noTip,
            .lafifMaqrun: .noTip,
        ],
        // أَنْتُمْ: اُكْتُبُوا
        .p2mp: [
            .salim:       .tip(.doerAmrAntum),
            .mahmuz:      .tip(.doerAmrAntum),
            .mudaaf:      .tip(.doerAmrAntum),
            .mithalWaw:   .tip(.doerAmrAntum),
            .mithalYa:    .tip(.doerAmrAntum),
            .ajwafWaw:    .tip(.doerAmrAntum),
            .ajwafYa:     .tip(.doerAmrAntum),
            .naqisWaw:    .tip(.doerAmrAntum),
            .naqisYa:     .tip(.doerAmrAntum),
            .lafifMafruq: .noTip,
            .lafifMaqrun: .noTip,
        ],
        // أَنْتِ: اُكْتُبِي
        .p2fs: [
            .salim:       .tip(.doerAmrAnti),
            .mahmuz:      .tip(.doerAmrAnti),
            .mudaaf:      .tip(.doerAmrAnti),
            .mithalWaw:   .tip(.doerAmrAnti),
            .mithalYa:    .tip(.doerAmrAnti),
            .ajwafWaw:    .tip(.doerAmrAnti),
            .ajwafYa:     .tip(.doerAmrAnti),
            .naqisWaw:    .tip(.doerAmrAnti),
            .naqisYa:     .tip(.doerAmrAnti),
            .lafifMafruq: .noTip,
            .lafifMaqrun: .noTip,
        ],
        // أَنْتُمَا (f): اُكْتُبَا
        .p2fd: [
            .salim:       .tip(.doerAmrAntuma),
            .mahmuz:      .tip(.doerAmrAntuma),
            .mudaaf:      .tip(.doerAmrAntuma),
            .mithalWaw:   .tip(.doerAmrAntuma),
            .mithalYa:    .tip(.doerAmrAntuma),
            .ajwafWaw:    .tip(.doerAmrAntuma),
            .ajwafYa:     .tip(.doerAmrAntuma),
            .naqisWaw:    .tip(.doerAmrAntumaDefective),
            .naqisYa:     .tip(.doerAmrAntumaDefective),
            .lafifMafruq: .noTip,
            .lafifMaqrun: .noTip,
        ],
        // أَنْتُنَّ: اُكْتُبْنَ · اُدْعُونَ
        .p2fp: [
            .salim:       .tip(.doerAmrAntunna),
            .mahmuz:      .tip(.doerAmrAntunna),
            .mudaaf:      .tip(.doerAmrAntunna),
            .mithalWaw:   .tip(.doerAmrAntunna),
            .mithalYa:    .tip(.doerAmrAntunna),
            .ajwafWaw:    .tip(.doerAmrAntunna),
            .ajwafYa:     .tip(.doerAmrAntunna),
            .naqisWaw:    .tip(.doerAmrAntunnaDefective),
            .naqisYa:     .tip(.doerAmrAntunnaDefective),
            .lafifMafruq: .noTip,
            .lafifMaqrun: .noTip,
        ],
    ]
}
