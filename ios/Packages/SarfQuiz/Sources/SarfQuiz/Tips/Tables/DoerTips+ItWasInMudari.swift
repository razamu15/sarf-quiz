// The doer row's grid for a muḍāriʿ: the pronoun it was, by verb type, each cell naming that pronoun's prefix and ending.

import SarfCore

extension Tip {
    /// هُوَ in the muḍāriʿ: يَكْتُبُ.
    static let doerMudariHuwa = Tip(
        id: "doer-mudari-huwa",
        english: "The prefix يـ with no ending is هُوَ.",
        arabicExample: "يَكْتُبُ")

    /// هُوَ in a defective muḍāriʿ, which ends in the root's weak letter: يَدْعُو, يَرْمِي, يُدْعَى.
    static let doerMudariHuwaDefective = Tip(
        id: "doer-mudari-huwa-defective",
        english: "In a nāqiṣ verb, the prefix يـ with no ending is هُوَ. A و, ي or ى on the end stands for the "
            + "root's last letter.",
        arabicExample: "يَدْعُو · يَرْمِي")

    /// هُمَا in the muḍāriʿ: يَكْتُبَانِ, لَنْ يَكْتُبَا.
    static let doerMudariHuma = Tip(
        id: "doer-mudari-huma",
        english: "The prefix يـ with the ending ـَانِ, or ـَا once the nūn drops, is هُمَا.",
        arabicExample: "يَكْتُبَانِ · لَنْ يَكْتُبَا")

    /// هُمَا in a nāqiṣ muḍāriʿ, one fatḥa from هُمْ: لَنْ يَدْعُوَا, لَنْ يَدْعُوا.
    static let doerMudariHumaDefective = Tip(
        id: "doer-mudari-huma-defective",
        english: "In a nāqiṣ verb, the prefix يـ with a و or ي before the ending ـَانِ, or ـَا once the nūn drops, "
            + "is هُمَا. The و or ي has a fatḥa.",
        arabicExample: "لَنْ يَدْعُوَا · لَنْ يَدْعُوا")

    /// هُمْ in the muḍāriʿ: يَكْتُبُونَ, لَنْ يَكْتُبُوا.
    static let doerMudariHum = Tip(
        id: "doer-mudari-hum",
        english: "The prefix يـ with the ending ـونَ, or ـوا once the nūn drops, is هُمْ.",
        arabicExample: "يَكْتُبُونَ · لَنْ يَكْتُبُوا")

    /// هِيَ and أَنْتَ in the muḍāriʿ, which are always written the same: تَكْتُبُ.
    static let doerMudariHiyaOrAnta = Tip(
        id: "doer-mudari-hiya-or-anta",
        english: "The prefix تـ with no ending is هِيَ or أَنْتَ.",
        arabicExample: "تَكْتُبُ")

    /// هِيَ and أَنْتَ in a defective muḍāriʿ: تَدْعُو, تَرْمِي.
    static let doerMudariHiyaOrAntaDefective = Tip(
        id: "doer-mudari-hiya-or-anta-defective",
        english: "In a nāqiṣ verb, the prefix تـ with no ending is هِيَ or أَنْتَ. A و, ي or ى on the end stands "
            + "for the root's last letter.",
        arabicExample: "تَدْعُو · تَرْمِي")

    /// هُمَا (f) and أَنْتُمَا in the muḍāriʿ, which are always written the same: تَكْتُبَانِ.
    static let doerMudariHumaFeminineOrAntuma = Tip(
        id: "doer-mudari-huma-feminine-or-antuma",
        english: "The prefix تـ with the ending ـَانِ, or ـَا once the nūn drops, is هُمَا (f) or أَنْتُمَا.",
        arabicExample: "تَكْتُبَانِ · لَنْ تَكْتُبَا")

    /// هُمَا (f) and أَنْتُمَا in a nāqiṣ muḍāriʿ, one fatḥa from أَنْتُمْ: لَنْ تَدْعُوَا, لَنْ تَدْعُوا.
    static let doerMudariHumaFeminineOrAntumaDefective = Tip(
        id: "doer-mudari-huma-feminine-or-antuma-defective",
        english: "In a nāqiṣ verb, the prefix تـ with a و or ي before the ending ـَانِ, or ـَا once the nūn drops, "
            + "is هُمَا (f) or أَنْتُمَا. The و or ي has a fatḥa.",
        arabicExample: "لَنْ تَدْعُوَا · لَنْ تَدْعُوا")

    /// هُنَّ in the muḍāriʿ: يَكْتُبْنَ.
    static let doerMudariHunna = Tip(
        id: "doer-mudari-hunna",
        english: "The prefix يـ with the ending ـْنَ is هُنَّ.",
        arabicExample: "يَكْتُبْنَ")

    /// هُنَّ in a defective muḍāriʿ: يَدْعُونَ, يَرْمِينَ, يُدْعَيْنَ.
    static let doerMudariHunnaDefective = Tip(
        id: "doer-mudari-hunna-defective",
        english: "In a nāqiṣ verb, هُنَّ is the prefix يـ, then the root's last letter as و or ي, then ـنَ.",
        arabicExample: "يَدْعُونَ · يَرْمِينَ")

    /// أَنْتُمْ in the muḍāriʿ: تَكْتُبُونَ, لَنْ تَكْتُبُوا.
    static let doerMudariAntum = Tip(
        id: "doer-mudari-antum",
        english: "The prefix تـ with the ending ـونَ, or ـوا once the nūn drops, is أَنْتُمْ.",
        arabicExample: "تَكْتُبُونَ · لَنْ تَكْتُبُوا")

    /// أَنْتِ in the muḍāriʿ: تَكْتُبِينَ, لَنْ تَكْتُبِي.
    static let doerMudariAnti = Tip(
        id: "doer-mudari-anti",
        english: "The prefix تـ with the ending ـينَ, or ـي once the nūn drops, is أَنْتِ.",
        arabicExample: "تَكْتُبِينَ · لَنْ تَكْتُبِي")

    /// أَنْتِ in a defective muḍāriʿ whose root ends in ي, where the marfūʿ is أَنْتُنَّ too: تَرْمِينَ.
    static let doerMudariAntiDefectiveYai = Tip(
        id: "doer-mudari-anti-defective-yai",
        english: "In a nāqiṣ verb whose root ends in ي, the marfūʿ أَنْتِ and أَنْتُنَّ are both the prefix تـ "
            + "with ـينَ. Once the nūn drops, ـي alone is أَنْتِ.",
        arabicExample: "تَرْمِينَ · لَنْ تَرْمِي")

    /// أَنْتُنَّ in the muḍāriʿ: تَكْتُبْنَ.
    static let doerMudariAntunna = Tip(
        id: "doer-mudari-antunna",
        english: "The prefix تـ with the ending ـْنَ is أَنْتُنَّ.",
        arabicExample: "تَكْتُبْنَ")

    /// أَنْتُنَّ in a defective muḍāriʿ whose root ends in و: تَدْعُونَ, تُدْعَيْنَ.
    static let doerMudariAntunnaDefective = Tip(
        id: "doer-mudari-antunna-defective",
        english: "In a nāqiṣ verb, أَنْتُنَّ is the prefix تـ, then the root's last letter as و or ي, then ـنَ.",
        arabicExample: "تَدْعُونَ · تُدْعَيْنَ")

    /// أَنْتُنَّ in a defective muḍāriʿ whose root ends in ي, where the marfūʿ is أَنْتِ too: تَرْمِينَ.
    static let doerMudariAntunnaDefectiveYai = Tip(
        id: "doer-mudari-antunna-defective-yai",
        english: "In a nāqiṣ verb whose root ends in ي, أَنْتُنَّ is the prefix تـ, the root's ي, then ـنَ. The "
            + "marfūʿ أَنْتِ is written the same.",
        arabicExample: "تَرْمِينَ")

    /// أَنَا in the muḍāriʿ: أَكْتُبُ.
    static let doerMudariAna = Tip(
        id: "doer-mudari-ana",
        english: "The prefix أ is أَنَا.",
        arabicExample: "أَكْتُبُ")

    /// أَنَا in a hamzated muḍāriʿ, where the prefix meets the root's hamza: آخُذُ.
    static let doerMudariAnaHamzated = Tip(
        id: "doer-mudari-ana-hamzated",
        english: "The prefix أ is أَنَا. Before the root's hamza it is written آ.",
        arabicExample: "آخُذُ · أَكْتُبُ")

    /// نَحْنُ in the muḍāriʿ: نَكْتُبُ.
    static let doerMudariNahnu = Tip(
        id: "doer-mudari-nahnu",
        english: "The prefix نـ is نَحْنُ.",
        arabicExample: "نَكْتُبُ")
}

// CHOICE: a dictionary written out in full, as the Voice grids are; a missing cell
// compiles, and the cell check in DoerTipGridTests fails on it.
extension DoerTips {
    /// The pronoun it was, in a muḍāriʿ: the cell for each pronoun and verb type,
    /// the same in both voices and every mood. The two lafīf types have no
    /// engine, so no words, and their cells are none.
    ///
    ///     تَكْتُبِينَ, it was أَنْتِ     doerMudariAnti
    ///     تَرْمِينَ, it was أَنْتِ       doerMudariAntiDefectiveYai
    ///
    /// Used by: itWasCell(_:on:).
    static let itWasInMudari: [PronounSlot: [VerbType: TipCell]] = [
        // هُوَ: يَكْتُبُ · يَدْعُو
        .p3ms: [
            .salim:       .tip(.doerMudariHuwa),
            .mahmuz:      .tip(.doerMudariHuwa),
            .mudaaf:      .tip(.doerMudariHuwa),
            .mithalWaw:   .tip(.doerMudariHuwa),
            .mithalYa:    .tip(.doerMudariHuwa),
            .ajwafWaw:    .tip(.doerMudariHuwa),
            .ajwafYa:     .tip(.doerMudariHuwa),
            .naqisWaw:    .tip(.doerMudariHuwaDefective),
            .naqisYa:     .tip(.doerMudariHuwaDefective),
            .lafifMafruq: .noTip,
            .lafifMaqrun: .noTip,
        ],
        // هُمَا: يَكْتُبَانِ
        .p3md: [
            .salim:       .tip(.doerMudariHuma),
            .mahmuz:      .tip(.doerMudariHuma),
            .mudaaf:      .tip(.doerMudariHuma),
            .mithalWaw:   .tip(.doerMudariHuma),
            .mithalYa:    .tip(.doerMudariHuma),
            .ajwafWaw:    .tip(.doerMudariHuma),
            .ajwafYa:     .tip(.doerMudariHuma),
            .naqisWaw:    .tip(.doerMudariHumaDefective),
            .naqisYa:     .tip(.doerMudariHumaDefective),
            .lafifMafruq: .noTip,
            .lafifMaqrun: .noTip,
        ],
        // هُمْ: يَكْتُبُونَ
        .p3mp: [
            .salim:       .tip(.doerMudariHum),
            .mahmuz:      .tip(.doerMudariHum),
            .mudaaf:      .tip(.doerMudariHum),
            .mithalWaw:   .tip(.doerMudariHum),
            .mithalYa:    .tip(.doerMudariHum),
            .ajwafWaw:    .tip(.doerMudariHum),
            .ajwafYa:     .tip(.doerMudariHum),
            .naqisWaw:    .tip(.doerMudariHum),
            .naqisYa:     .tip(.doerMudariHum),
            .lafifMafruq: .noTip,
            .lafifMaqrun: .noTip,
        ],
        // هِيَ: تَكْتُبُ · تَدْعُو
        .p3fs: [
            .salim:       .tip(.doerMudariHiyaOrAnta),
            .mahmuz:      .tip(.doerMudariHiyaOrAnta),
            .mudaaf:      .tip(.doerMudariHiyaOrAnta),
            .mithalWaw:   .tip(.doerMudariHiyaOrAnta),
            .mithalYa:    .tip(.doerMudariHiyaOrAnta),
            .ajwafWaw:    .tip(.doerMudariHiyaOrAnta),
            .ajwafYa:     .tip(.doerMudariHiyaOrAnta),
            .naqisWaw:    .tip(.doerMudariHiyaOrAntaDefective),
            .naqisYa:     .tip(.doerMudariHiyaOrAntaDefective),
            .lafifMafruq: .noTip,
            .lafifMaqrun: .noTip,
        ],
        // هُمَا (f): تَكْتُبَانِ
        .p3fd: [
            .salim:       .tip(.doerMudariHumaFeminineOrAntuma),
            .mahmuz:      .tip(.doerMudariHumaFeminineOrAntuma),
            .mudaaf:      .tip(.doerMudariHumaFeminineOrAntuma),
            .mithalWaw:   .tip(.doerMudariHumaFeminineOrAntuma),
            .mithalYa:    .tip(.doerMudariHumaFeminineOrAntuma),
            .ajwafWaw:    .tip(.doerMudariHumaFeminineOrAntuma),
            .ajwafYa:     .tip(.doerMudariHumaFeminineOrAntuma),
            .naqisWaw:    .tip(.doerMudariHumaFeminineOrAntumaDefective),
            .naqisYa:     .tip(.doerMudariHumaFeminineOrAntumaDefective),
            .lafifMafruq: .noTip,
            .lafifMaqrun: .noTip,
        ],
        // هُنَّ: يَكْتُبْنَ · يَدْعُونَ
        .p3fp: [
            .salim:       .tip(.doerMudariHunna),
            .mahmuz:      .tip(.doerMudariHunna),
            .mudaaf:      .tip(.doerMudariHunna),
            .mithalWaw:   .tip(.doerMudariHunna),
            .mithalYa:    .tip(.doerMudariHunna),
            .ajwafWaw:    .tip(.doerMudariHunna),
            .ajwafYa:     .tip(.doerMudariHunna),
            .naqisWaw:    .tip(.doerMudariHunnaDefective),
            .naqisYa:     .tip(.doerMudariHunnaDefective),
            .lafifMafruq: .noTip,
            .lafifMaqrun: .noTip,
        ],
        // أَنْتَ: تَكْتُبُ · تَدْعُو
        .p2ms: [
            .salim:       .tip(.doerMudariHiyaOrAnta),
            .mahmuz:      .tip(.doerMudariHiyaOrAnta),
            .mudaaf:      .tip(.doerMudariHiyaOrAnta),
            .mithalWaw:   .tip(.doerMudariHiyaOrAnta),
            .mithalYa:    .tip(.doerMudariHiyaOrAnta),
            .ajwafWaw:    .tip(.doerMudariHiyaOrAnta),
            .ajwafYa:     .tip(.doerMudariHiyaOrAnta),
            .naqisWaw:    .tip(.doerMudariHiyaOrAntaDefective),
            .naqisYa:     .tip(.doerMudariHiyaOrAntaDefective),
            .lafifMafruq: .noTip,
            .lafifMaqrun: .noTip,
        ],
        // أَنْتُمَا (m): تَكْتُبَانِ
        .p2md: [
            .salim:       .tip(.doerMudariHumaFeminineOrAntuma),
            .mahmuz:      .tip(.doerMudariHumaFeminineOrAntuma),
            .mudaaf:      .tip(.doerMudariHumaFeminineOrAntuma),
            .mithalWaw:   .tip(.doerMudariHumaFeminineOrAntuma),
            .mithalYa:    .tip(.doerMudariHumaFeminineOrAntuma),
            .ajwafWaw:    .tip(.doerMudariHumaFeminineOrAntuma),
            .ajwafYa:     .tip(.doerMudariHumaFeminineOrAntuma),
            .naqisWaw:    .tip(.doerMudariHumaFeminineOrAntumaDefective),
            .naqisYa:     .tip(.doerMudariHumaFeminineOrAntumaDefective),
            .lafifMafruq: .noTip,
            .lafifMaqrun: .noTip,
        ],
        // أَنْتُمْ: تَكْتُبُونَ
        .p2mp: [
            .salim:       .tip(.doerMudariAntum),
            .mahmuz:      .tip(.doerMudariAntum),
            .mudaaf:      .tip(.doerMudariAntum),
            .mithalWaw:   .tip(.doerMudariAntum),
            .mithalYa:    .tip(.doerMudariAntum),
            .ajwafWaw:    .tip(.doerMudariAntum),
            .ajwafYa:     .tip(.doerMudariAntum),
            .naqisWaw:    .tip(.doerMudariAntum),
            .naqisYa:     .tip(.doerMudariAntum),
            .lafifMafruq: .noTip,
            .lafifMaqrun: .noTip,
        ],
        // أَنْتِ: تَكْتُبِينَ · تَرْمِينَ
        .p2fs: [
            .salim:       .tip(.doerMudariAnti),
            .mahmuz:      .tip(.doerMudariAnti),
            .mudaaf:      .tip(.doerMudariAnti),
            .mithalWaw:   .tip(.doerMudariAnti),
            .mithalYa:    .tip(.doerMudariAnti),
            .ajwafWaw:    .tip(.doerMudariAnti),
            .ajwafYa:     .tip(.doerMudariAnti),
            .naqisWaw:    .tip(.doerMudariAnti),
            .naqisYa:     .tip(.doerMudariAntiDefectiveYai),
            .lafifMafruq: .noTip,
            .lafifMaqrun: .noTip,
        ],
        // أَنْتُمَا (f): تَكْتُبَانِ
        .p2fd: [
            .salim:       .tip(.doerMudariHumaFeminineOrAntuma),
            .mahmuz:      .tip(.doerMudariHumaFeminineOrAntuma),
            .mudaaf:      .tip(.doerMudariHumaFeminineOrAntuma),
            .mithalWaw:   .tip(.doerMudariHumaFeminineOrAntuma),
            .mithalYa:    .tip(.doerMudariHumaFeminineOrAntuma),
            .ajwafWaw:    .tip(.doerMudariHumaFeminineOrAntuma),
            .ajwafYa:     .tip(.doerMudariHumaFeminineOrAntuma),
            .naqisWaw:    .tip(.doerMudariHumaFeminineOrAntumaDefective),
            .naqisYa:     .tip(.doerMudariHumaFeminineOrAntumaDefective),
            .lafifMafruq: .noTip,
            .lafifMaqrun: .noTip,
        ],
        // أَنْتُنَّ: تَكْتُبْنَ · تَدْعُونَ · تَرْمِينَ
        .p2fp: [
            .salim:       .tip(.doerMudariAntunna),
            .mahmuz:      .tip(.doerMudariAntunna),
            .mudaaf:      .tip(.doerMudariAntunna),
            .mithalWaw:   .tip(.doerMudariAntunna),
            .mithalYa:    .tip(.doerMudariAntunna),
            .ajwafWaw:    .tip(.doerMudariAntunna),
            .ajwafYa:     .tip(.doerMudariAntunna),
            .naqisWaw:    .tip(.doerMudariAntunnaDefective),
            .naqisYa:     .tip(.doerMudariAntunnaDefectiveYai),
            .lafifMafruq: .noTip,
            .lafifMaqrun: .noTip,
        ],
        // أَنَا: أَكْتُبُ · آخُذُ · أَدْعُو
        .p1s: [
            .salim:       .tip(.doerMudariAna),
            .mahmuz:      .tip(.doerMudariAnaHamzated),
            .mudaaf:      .tip(.doerMudariAna),
            .mithalWaw:   .tip(.doerMudariAna),
            .mithalYa:    .tip(.doerMudariAna),
            .ajwafWaw:    .tip(.doerMudariAna),
            .ajwafYa:     .tip(.doerMudariAna),
            .naqisWaw:    .tip(.doerMudariAna),
            .naqisYa:     .tip(.doerMudariAna),
            .lafifMafruq: .noTip,
            .lafifMaqrun: .noTip,
        ],
        // نَحْنُ: نَكْتُبُ · نَدْعُو
        .p1p: [
            .salim:       .tip(.doerMudariNahnu),
            .mahmuz:      .tip(.doerMudariNahnu),
            .mudaaf:      .tip(.doerMudariNahnu),
            .mithalWaw:   .tip(.doerMudariNahnu),
            .mithalYa:    .tip(.doerMudariNahnu),
            .ajwafWaw:    .tip(.doerMudariNahnu),
            .ajwafYa:     .tip(.doerMudariNahnu),
            .naqisWaw:    .tip(.doerMudariNahnu),
            .naqisYa:     .tip(.doerMudariNahnu),
            .lafifMafruq: .noTip,
            .lafifMaqrun: .noTip,
        ],
    ]
}
