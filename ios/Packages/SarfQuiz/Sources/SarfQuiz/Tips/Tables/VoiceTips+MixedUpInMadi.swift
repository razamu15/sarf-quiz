// The Voice grid for a māḍī: maʿrūf and majhūl mixed up, one cell for every form and verb type.

import SarfCore

// CHOICE: a dictionary written out in full, not a switch, so the grid reads as the
// table it is; a missing cell compiles, and the cell check in TipGridTests fails on it.
// CHOICE: a split shared by several cells is one named value below, not fourteen
// pronouns copied into each.
extension VoiceTips {
    // FUTURE FIX, a قُلْتُ-type voice tip: a shortened Form I ajwaf māḍī gets none. "Here a ḍamma
    // on the first letter is maʿrūf and a kasra is majhūl" is true of قُلْتُ and not of خِفْتُ, and the
    // grid has no side for the bāb.
    /// Maʿrūf and majhūl mixed up on a māḍī, either way round: the cell for each
    /// form and verb type. The two lafīf types have no engine, so no words, and
    /// their cells are none.
    ///
    ///     كَتَبَ · كُتِبَ       Form I sālim      voiceDammaThenKasra
    ///     قَالَ · قِيلَ        Form I ajwaf      voiceHollowFirstVowel for هُوَ
    ///     دَعَوْا · دُعُوا     Form I nāqiṣ      none for هُمْ
    ///
    /// Used by: mixedUpCell(on:).
    static let mixedUpInMadi: [VerbForm: [VerbType: TipCell]] = [
        .i: [
            .salim:       .tip(.voiceDammaThenKasra),
            .mahmuz:      .tip(.voiceDammaThenKasra),
            .mudaaf:      .byPronoun(doubledFormIInMadi),
            .mithalWaw:   .tip(.voiceDammaThenKasra),
            .mithalYa:    .tip(.voiceDammaThenKasra),
            .ajwafWaw:    .byPronoun(hollowFormIInMadi),
            .ajwafYa:     .byPronoun(hollowFormIInMadi),
            .naqisWaw:    .byPronoun(defectiveInMadi),
            .naqisYa:     .byPronoun(defectiveInMadi),
            .lafifMafruq: .noTip,
            .lafifMaqrun: .noTip,
        ],
        .ii: [
            .salim:       .tip(.voiceDammaThenKasra),
            .mahmuz:      .tip(.voiceDammaThenKasra),
            .mudaaf:      .tip(.voiceDammaThenKasra),
            .mithalWaw:   .tip(.voiceDammaThenKasra),
            .mithalYa:    .tip(.voiceDammaThenKasra),
            .ajwafWaw:    .tip(.voiceDammaThenKasra),
            .ajwafYa:     .tip(.voiceDammaThenKasra),
            .naqisWaw:    .byPronoun(defectiveInMadi),
            .naqisYa:     .byPronoun(defectiveInMadi),
            .lafifMafruq: .noTip,
            .lafifMaqrun: .noTip,
        ],
        .iii: [
            .salim:       .tip(.voiceDammaThenKasra),
            .mahmuz:      .tip(.voiceDammaThenKasra),
            .mudaaf:      .tip(.voiceDammaThenKasra),
            .mithalWaw:   .tip(.voiceDammaThenKasra),
            .mithalYa:    .tip(.voiceDammaThenKasra),
            .ajwafWaw:    .tip(.voiceDammaThenKasra),
            .ajwafYa:     .tip(.voiceDammaThenKasra),
            .naqisWaw:    .byPronoun(defectiveInMadi),
            .naqisYa:     .byPronoun(defectiveInMadi),
            .lafifMafruq: .noTip,
            .lafifMaqrun: .noTip,
        ],
        .iv: [
            .salim:       .tip(.voiceDammaThenKasra),
            .mahmuz:      .tip(.voiceDammaThenKasra),
            .mudaaf:      .tip(.voiceDammaThenKasra),
            .mithalWaw:   .tip(.voiceDammaThenKasra),
            .mithalYa:    .tip(.voiceDammaThenKasra),
            .ajwafWaw:    .tip(.voiceDammaThenKasra),
            .ajwafYa:     .tip(.voiceDammaThenKasra),
            .naqisWaw:    .byPronoun(defectiveInMadi),
            .naqisYa:     .byPronoun(defectiveInMadi),
            .lafifMafruq: .noTip,
            .lafifMaqrun: .noTip,
        ],
        .v: [
            .salim:       .tip(.voiceDammaThenKasra),
            .mahmuz:      .tip(.voiceDammaThenKasra),
            .mudaaf:      .tip(.voiceDammaThenKasra),
            .mithalWaw:   .tip(.voiceDammaThenKasra),
            .mithalYa:    .tip(.voiceDammaThenKasra),
            .ajwafWaw:    .tip(.voiceDammaThenKasra),
            .ajwafYa:     .tip(.voiceDammaThenKasra),
            .naqisWaw:    .byPronoun(defectiveInMadi),
            .naqisYa:     .byPronoun(defectiveInMadi),
            .lafifMafruq: .noTip,
            .lafifMaqrun: .noTip,
        ],
        .vi: [
            .salim:       .tip(.voiceDammaThenKasra),
            .mahmuz:      .tip(.voiceDammaThenKasra),
            .mudaaf:      .tip(.voiceDammaThenKasra),
            .mithalWaw:   .tip(.voiceDammaThenKasra),
            .mithalYa:    .tip(.voiceDammaThenKasra),
            .ajwafWaw:    .tip(.voiceDammaThenKasra),
            .ajwafYa:     .tip(.voiceDammaThenKasra),
            .naqisWaw:    .byPronoun(defectiveInMadi),
            .naqisYa:     .byPronoun(defectiveInMadi),
            .lafifMafruq: .noTip,
            .lafifMaqrun: .noTip,
        ],
        // Form VII has no majhūl: its maʿrūf words land here.
        .vii: [
            .salim:       .tip(.voiceDammaThenKasra),
            .mahmuz:      .tip(.voiceDammaThenKasra),
            .mudaaf:      .tip(.voiceDammaThenKasra),
            .mithalWaw:   .tip(.voiceDammaThenKasra),
            .mithalYa:    .tip(.voiceDammaThenKasra),
            .ajwafWaw:    .tip(.voiceDammaThenKasra),
            .ajwafYa:     .tip(.voiceDammaThenKasra),
            .naqisWaw:    .byPronoun(defectiveInMadi),
            .naqisYa:     .byPronoun(defectiveInMadi),
            .lafifMafruq: .noTip,
            .lafifMaqrun: .noTip,
        ],
        .viii: [
            .salim:       .tip(.voiceDammaThenKasra),
            .mahmuz:      .tip(.voiceDammaThenKasra),
            .mudaaf:      .byPronoun(doubledFormVIIIInMadi),
            .mithalWaw:   .tip(.voiceDammaThenKasra),
            .mithalYa:    .tip(.voiceDammaThenKasra),
            .ajwafWaw:    .tip(.voiceDammaThenKasra),
            .ajwafYa:     .tip(.voiceDammaThenKasra),
            .naqisWaw:    .byPronoun(defectiveInMadi),
            .naqisYa:     .byPronoun(defectiveInMadi),
            .lafifMafruq: .noTip,
            .lafifMaqrun: .noTip,
        ],
        // Form IX has no words.
        .ix: [
            .salim:       .noTip,
            .mahmuz:      .noTip,
            .mudaaf:      .noTip,
            .mithalWaw:   .noTip,
            .mithalYa:    .noTip,
            .ajwafWaw:    .noTip,
            .ajwafYa:     .noTip,
            .naqisWaw:    .noTip,
            .naqisYa:     .noTip,
            .lafifMafruq: .noTip,
            .lafifMaqrun: .noTip,
        ],
        .x: [
            .salim:       .tip(.voiceDammaThenKasra),
            .mahmuz:      .tip(.voiceDammaThenKasra),
            .mudaaf:      .tip(.voiceDammaThenKasra),
            .mithalWaw:   .tip(.voiceDammaThenKasra),
            .mithalYa:    .tip(.voiceDammaThenKasra),
            .ajwafWaw:    .tip(.voiceDammaThenKasra),
            .ajwafYa:     .tip(.voiceDammaThenKasra),
            .naqisWaw:    .byPronoun(defectiveInMadi),
            .naqisYa:     .byPronoun(defectiveInMadi),
            .lafifMafruq: .noTip,
            .lafifMaqrun: .noTip,
        ],
    ]

    /// Form I muḍāʿaf: the five pronouns that end in no consonant merge into a shadda,
    /// مَدَّ · مُدَّ; the nine others keep both letters, مَدَدْتُ · مُدِدْتُ.
    ///
    /// Used by: mixedUpInMadi.
    static let doubledFormIInMadi = TipsByPronoun(
        p3ms: .voiceDoubledDamma, p3md: .voiceDoubledDamma, p3mp: .voiceDoubledDamma,
        p3fs: .voiceDoubledDamma, p3fd: .voiceDoubledDamma, p3fp: .voiceDammaThenKasra,
        p2ms: .voiceDammaThenKasra, p2md: .voiceDammaThenKasra, p2mp: .voiceDammaThenKasra,
        p2fs: .voiceDammaThenKasra, p2fd: .voiceDammaThenKasra, p2fp: .voiceDammaThenKasra,
        p1s: .voiceDammaThenKasra, p1p: .voiceDammaThenKasra)

    /// Form I ajwaf: the five pronouns that keep the long vowel, قَالَ · قِيلَ. The nine
    /// others shorten it, and their maʿrūf can open on a kasra too (نِمْتُ, بِعْتُ), so
    /// they have no tip.
    ///
    /// Used by: mixedUpInMadi.
    static let hollowFormIInMadi = TipsByPronoun(
        p3ms: .voiceHollowFirstVowel, p3md: .voiceHollowFirstVowel, p3mp: .voiceHollowFirstVowel,
        p3fs: .voiceHollowFirstVowel, p3fd: .voiceHollowFirstVowel, p3fp: nil,
        p2ms: nil, p2md: nil, p2mp: nil,
        p2fs: nil, p2fd: nil, p2fp: nil,
        p1s: nil, p1p: nil)

    /// Form VIII muḍāʿaf: the five merged pronouns have no tip (اُشْتُقَّ takes a ḍamma
    /// on its tāʾ too, and no kasra); the nine others carry the usual marks, اُشْتُقِقْتُ.
    ///
    /// Used by: mixedUpInMadi.
    static let doubledFormVIIIInMadi = TipsByPronoun(
        p3ms: nil, p3md: nil, p3mp: nil,
        p3fs: nil, p3fd: nil, p3fp: .voiceDammaThenKasra,
        p2ms: .voiceDammaThenKasra, p2md: .voiceDammaThenKasra, p2mp: .voiceDammaThenKasra,
        p2fs: .voiceDammaThenKasra, p2fd: .voiceDammaThenKasra, p2fp: .voiceDammaThenKasra,
        p1s: .voiceDammaThenKasra, p1p: .voiceDammaThenKasra)

    /// Nāqiṣ: هُمْ loses the kasra with the weak letter, دَعَوْا · دُعُوا, so it has no tip;
    /// every other pronoun carries the usual marks, دُعِيَ.
    ///
    /// Used by: mixedUpInMadi.
    static let defectiveInMadi = TipsByPronoun(
        p3ms: .voiceDammaThenKasra, p3md: .voiceDammaThenKasra, p3mp: nil,
        p3fs: .voiceDammaThenKasra, p3fd: .voiceDammaThenKasra, p3fp: .voiceDammaThenKasra,
        p2ms: .voiceDammaThenKasra, p2md: .voiceDammaThenKasra, p2mp: .voiceDammaThenKasra,
        p2fs: .voiceDammaThenKasra, p2fd: .voiceDammaThenKasra, p2fp: .voiceDammaThenKasra,
        p1s: .voiceDammaThenKasra, p1p: .voiceDammaThenKasra)
}
