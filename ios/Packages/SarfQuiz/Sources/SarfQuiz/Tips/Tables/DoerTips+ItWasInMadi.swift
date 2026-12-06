// The doer row's grid for a māḍī: the pronoun it was, by verb type, each cell naming that pronoun's ending.

import SarfCore

extension Tip {
    /// هُوَ in the māḍī: كَتَبَ.
    static let doerMadiHuwa = Tip(
        id: "doer-madi-huwa",
        english: "A māḍī with no ending is هُوَ.",
        arabicExample: "كَتَبَ")

    /// هُوَ in a defective māḍī, which ends in the root's weak letter: دَعَا, رَمَى, دُعِيَ.
    static let doerMadiHuwaDefective = Tip(
        id: "doer-madi-huwa-defective",
        english: "In a defective verb, هُوَ has no ending. The ا, ى or ي on the end stands for the root's last letter.",
        arabicExample: "دَعَا · رَمَى")

    /// هُمَا in the māḍī: كَتَبَا.
    static let doerMadiHuma = Tip(
        id: "doer-madi-huma",
        english: "The ending ـَا is هُمَا.",
        arabicExample: "كَتَبَا")

    /// هُمَا in a defective māḍī, set apart from هُوَ's ا: دَعَوَا · دَعَا.
    static let doerMadiHumaDefective = Tip(
        id: "doer-madi-huma-defective",
        english: "In a defective verb, هُمَا has a و or ي before the ending ـَا.",
        arabicExample: "دَعَوَا · دَعَا")

    /// هُمْ in the māḍī: كَتَبُوا, دَعَوْا.
    static let doerMadiHum = Tip(
        id: "doer-madi-hum",
        english: "The ending ـوا is هُمْ.",
        arabicExample: "كَتَبُوا")

    /// هِيَ in the māḍī: كَتَبَتْ.
    static let doerMadiHiya = Tip(
        id: "doer-madi-hiya",
        english: "The ending ـَتْ is هِيَ.",
        arabicExample: "كَتَبَتْ")

    /// هُمَا (f) in the māḍī: كَتَبَتَا.
    static let doerMadiHumaFeminine = Tip(
        id: "doer-madi-huma-feminine",
        english: "The ending ـَتَا is هُمَا (f).",
        arabicExample: "كَتَبَتَا")

    /// هُنَّ in the māḍī: كَتَبْنَ, دَعَوْنَ.
    static let doerMadiHunna = Tip(
        id: "doer-madi-hunna",
        english: "The ending ـنَ is هُنَّ.",
        arabicExample: "كَتَبْنَ")

    /// أَنْتَ in the māḍī: كَتَبْتَ.
    static let doerMadiAnta = Tip(
        id: "doer-madi-anta",
        english: "The ending ـتَ is أَنْتَ.",
        arabicExample: "كَتَبْتَ")

    /// أَنْتُمَا in the māḍī, for two men and for two women: كَتَبْتُمَا.
    static let doerMadiAntuma = Tip(
        id: "doer-madi-antuma",
        english: "The ending ـتُمَا is أَنْتُمَا, for two men or two women.",
        arabicExample: "كَتَبْتُمَا")

    /// أَنْتُمْ in the māḍī: كَتَبْتُم.
    static let doerMadiAntum = Tip(
        id: "doer-madi-antum",
        english: "The ending ـتُم is أَنْتُمْ.",
        arabicExample: "كَتَبْتُم")

    /// أَنْتِ in the māḍī: كَتَبْتِ.
    static let doerMadiAnti = Tip(
        id: "doer-madi-anti",
        english: "The ending ـتِ is أَنْتِ.",
        arabicExample: "كَتَبْتِ")

    /// أَنْتُنَّ in the māḍī: كَتَبْتُنَّ.
    static let doerMadiAntunna = Tip(
        id: "doer-madi-antunna",
        english: "The ending ـتُنَّ is أَنْتُنَّ.",
        arabicExample: "كَتَبْتُنَّ")

    /// أَنَا in the māḍī: كَتَبْتُ.
    static let doerMadiAna = Tip(
        id: "doer-madi-ana",
        english: "The ending ـتُ is أَنَا.",
        arabicExample: "كَتَبْتُ")

    /// نَحْنُ in the māḍī: كَتَبْنَا.
    static let doerMadiNahnu = Tip(
        id: "doer-madi-nahnu",
        english: "The ending ـنَا is نَحْنُ.",
        arabicExample: "كَتَبْنَا")
}

// CHOICE: a dictionary written out in full, as the Voice grids are; a missing cell
// compiles, and the cell check in DoerTipGridTests fails on it.
extension DoerTips {
    /// The pronoun it was, in a māḍī: the cell for each pronoun and verb type,
    /// the same in both voices. The two lafīf types have no engine, so no words,
    /// and their cells are none.
    ///
    ///     كَتَبَتْ, it was هِيَ       doerMadiHiya
    ///     دَعَا, it was هُوَ          doerMadiHuwaDefective
    ///
    /// Used by: itWasCell(_:on:).
    static let itWasInMadi: [PronounSlot: [VerbType: TipCell]] = [
        // هُوَ: كَتَبَ · دَعَا
        .p3ms: [
            .salim:       .tip(.doerMadiHuwa),
            .mahmuz:      .tip(.doerMadiHuwa),
            .mudaaf:      .tip(.doerMadiHuwa),
            .mithalWaw:   .tip(.doerMadiHuwa),
            .mithalYa:    .tip(.doerMadiHuwa),
            .ajwafWaw:    .tip(.doerMadiHuwa),
            .ajwafYa:     .tip(.doerMadiHuwa),
            .naqisWaw:    .tip(.doerMadiHuwaDefective),
            .naqisYa:     .tip(.doerMadiHuwaDefective),
            .lafifMafruq: .noTip,
            .lafifMaqrun: .noTip,
        ],
        // هُمَا: كَتَبَا · دَعَوَا
        .p3md: [
            .salim:       .tip(.doerMadiHuma),
            .mahmuz:      .tip(.doerMadiHuma),
            .mudaaf:      .tip(.doerMadiHuma),
            .mithalWaw:   .tip(.doerMadiHuma),
            .mithalYa:    .tip(.doerMadiHuma),
            .ajwafWaw:    .tip(.doerMadiHuma),
            .ajwafYa:     .tip(.doerMadiHuma),
            .naqisWaw:    .tip(.doerMadiHumaDefective),
            .naqisYa:     .tip(.doerMadiHumaDefective),
            .lafifMafruq: .noTip,
            .lafifMaqrun: .noTip,
        ],
        // هُمْ: كَتَبُوا
        .p3mp: [
            .salim:       .tip(.doerMadiHum),
            .mahmuz:      .tip(.doerMadiHum),
            .mudaaf:      .tip(.doerMadiHum),
            .mithalWaw:   .tip(.doerMadiHum),
            .mithalYa:    .tip(.doerMadiHum),
            .ajwafWaw:    .tip(.doerMadiHum),
            .ajwafYa:     .tip(.doerMadiHum),
            .naqisWaw:    .tip(.doerMadiHum),
            .naqisYa:     .tip(.doerMadiHum),
            .lafifMafruq: .noTip,
            .lafifMaqrun: .noTip,
        ],
        // هِيَ: كَتَبَتْ
        .p3fs: [
            .salim:       .tip(.doerMadiHiya),
            .mahmuz:      .tip(.doerMadiHiya),
            .mudaaf:      .tip(.doerMadiHiya),
            .mithalWaw:   .tip(.doerMadiHiya),
            .mithalYa:    .tip(.doerMadiHiya),
            .ajwafWaw:    .tip(.doerMadiHiya),
            .ajwafYa:     .tip(.doerMadiHiya),
            .naqisWaw:    .tip(.doerMadiHiya),
            .naqisYa:     .tip(.doerMadiHiya),
            .lafifMafruq: .noTip,
            .lafifMaqrun: .noTip,
        ],
        // هُمَا (f): كَتَبَتَا
        .p3fd: [
            .salim:       .tip(.doerMadiHumaFeminine),
            .mahmuz:      .tip(.doerMadiHumaFeminine),
            .mudaaf:      .tip(.doerMadiHumaFeminine),
            .mithalWaw:   .tip(.doerMadiHumaFeminine),
            .mithalYa:    .tip(.doerMadiHumaFeminine),
            .ajwafWaw:    .tip(.doerMadiHumaFeminine),
            .ajwafYa:     .tip(.doerMadiHumaFeminine),
            .naqisWaw:    .tip(.doerMadiHumaFeminine),
            .naqisYa:     .tip(.doerMadiHumaFeminine),
            .lafifMafruq: .noTip,
            .lafifMaqrun: .noTip,
        ],
        // هُنَّ: كَتَبْنَ
        .p3fp: [
            .salim:       .tip(.doerMadiHunna),
            .mahmuz:      .tip(.doerMadiHunna),
            .mudaaf:      .tip(.doerMadiHunna),
            .mithalWaw:   .tip(.doerMadiHunna),
            .mithalYa:    .tip(.doerMadiHunna),
            .ajwafWaw:    .tip(.doerMadiHunna),
            .ajwafYa:     .tip(.doerMadiHunna),
            .naqisWaw:    .tip(.doerMadiHunna),
            .naqisYa:     .tip(.doerMadiHunna),
            .lafifMafruq: .noTip,
            .lafifMaqrun: .noTip,
        ],
        // أَنْتَ: كَتَبْتَ
        .p2ms: [
            .salim:       .tip(.doerMadiAnta),
            .mahmuz:      .tip(.doerMadiAnta),
            .mudaaf:      .tip(.doerMadiAnta),
            .mithalWaw:   .tip(.doerMadiAnta),
            .mithalYa:    .tip(.doerMadiAnta),
            .ajwafWaw:    .tip(.doerMadiAnta),
            .ajwafYa:     .tip(.doerMadiAnta),
            .naqisWaw:    .tip(.doerMadiAnta),
            .naqisYa:     .tip(.doerMadiAnta),
            .lafifMafruq: .noTip,
            .lafifMaqrun: .noTip,
        ],
        // أَنْتُمَا (m): كَتَبْتُمَا
        .p2md: [
            .salim:       .tip(.doerMadiAntuma),
            .mahmuz:      .tip(.doerMadiAntuma),
            .mudaaf:      .tip(.doerMadiAntuma),
            .mithalWaw:   .tip(.doerMadiAntuma),
            .mithalYa:    .tip(.doerMadiAntuma),
            .ajwafWaw:    .tip(.doerMadiAntuma),
            .ajwafYa:     .tip(.doerMadiAntuma),
            .naqisWaw:    .tip(.doerMadiAntuma),
            .naqisYa:     .tip(.doerMadiAntuma),
            .lafifMafruq: .noTip,
            .lafifMaqrun: .noTip,
        ],
        // أَنْتُمْ: كَتَبْتُم
        .p2mp: [
            .salim:       .tip(.doerMadiAntum),
            .mahmuz:      .tip(.doerMadiAntum),
            .mudaaf:      .tip(.doerMadiAntum),
            .mithalWaw:   .tip(.doerMadiAntum),
            .mithalYa:    .tip(.doerMadiAntum),
            .ajwafWaw:    .tip(.doerMadiAntum),
            .ajwafYa:     .tip(.doerMadiAntum),
            .naqisWaw:    .tip(.doerMadiAntum),
            .naqisYa:     .tip(.doerMadiAntum),
            .lafifMafruq: .noTip,
            .lafifMaqrun: .noTip,
        ],
        // أَنْتِ: كَتَبْتِ
        .p2fs: [
            .salim:       .tip(.doerMadiAnti),
            .mahmuz:      .tip(.doerMadiAnti),
            .mudaaf:      .tip(.doerMadiAnti),
            .mithalWaw:   .tip(.doerMadiAnti),
            .mithalYa:    .tip(.doerMadiAnti),
            .ajwafWaw:    .tip(.doerMadiAnti),
            .ajwafYa:     .tip(.doerMadiAnti),
            .naqisWaw:    .tip(.doerMadiAnti),
            .naqisYa:     .tip(.doerMadiAnti),
            .lafifMafruq: .noTip,
            .lafifMaqrun: .noTip,
        ],
        // أَنْتُمَا (f): كَتَبْتُمَا
        .p2fd: [
            .salim:       .tip(.doerMadiAntuma),
            .mahmuz:      .tip(.doerMadiAntuma),
            .mudaaf:      .tip(.doerMadiAntuma),
            .mithalWaw:   .tip(.doerMadiAntuma),
            .mithalYa:    .tip(.doerMadiAntuma),
            .ajwafWaw:    .tip(.doerMadiAntuma),
            .ajwafYa:     .tip(.doerMadiAntuma),
            .naqisWaw:    .tip(.doerMadiAntuma),
            .naqisYa:     .tip(.doerMadiAntuma),
            .lafifMafruq: .noTip,
            .lafifMaqrun: .noTip,
        ],
        // أَنْتُنَّ: كَتَبْتُنَّ
        .p2fp: [
            .salim:       .tip(.doerMadiAntunna),
            .mahmuz:      .tip(.doerMadiAntunna),
            .mudaaf:      .tip(.doerMadiAntunna),
            .mithalWaw:   .tip(.doerMadiAntunna),
            .mithalYa:    .tip(.doerMadiAntunna),
            .ajwafWaw:    .tip(.doerMadiAntunna),
            .ajwafYa:     .tip(.doerMadiAntunna),
            .naqisWaw:    .tip(.doerMadiAntunna),
            .naqisYa:     .tip(.doerMadiAntunna),
            .lafifMafruq: .noTip,
            .lafifMaqrun: .noTip,
        ],
        // أَنَا: كَتَبْتُ
        .p1s: [
            .salim:       .tip(.doerMadiAna),
            .mahmuz:      .tip(.doerMadiAna),
            .mudaaf:      .tip(.doerMadiAna),
            .mithalWaw:   .tip(.doerMadiAna),
            .mithalYa:    .tip(.doerMadiAna),
            .ajwafWaw:    .tip(.doerMadiAna),
            .ajwafYa:     .tip(.doerMadiAna),
            .naqisWaw:    .tip(.doerMadiAna),
            .naqisYa:     .tip(.doerMadiAna),
            .lafifMafruq: .noTip,
            .lafifMaqrun: .noTip,
        ],
        // نَحْنُ: كَتَبْنَا
        .p1p: [
            .salim:       .tip(.doerMadiNahnu),
            .mahmuz:      .tip(.doerMadiNahnu),
            .mudaaf:      .tip(.doerMadiNahnu),
            .mithalWaw:   .tip(.doerMadiNahnu),
            .mithalYa:    .tip(.doerMadiNahnu),
            .ajwafWaw:    .tip(.doerMadiNahnu),
            .ajwafYa:     .tip(.doerMadiNahnu),
            .naqisWaw:    .tip(.doerMadiNahnu),
            .naqisYa:     .tip(.doerMadiNahnu),
            .lafifMafruq: .noTip,
            .lafifMaqrun: .noTip,
        ],
    ]
}
