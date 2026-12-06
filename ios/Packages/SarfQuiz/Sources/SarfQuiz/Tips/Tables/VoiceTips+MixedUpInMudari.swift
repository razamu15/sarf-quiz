// The Voice grid for a muḍāriʿ: maʿrūf and majhūl mixed up, one cell for every form and verb type.

import SarfCore

// CHOICE: a dictionary written out in full, not a switch, so the grid reads as the
// table it is; a missing cell compiles, and the cell check in TipGridTests fails on it.
// CHOICE: a split shared by several cells is one named value below, not fourteen
// pronouns copied into each.
extension VoiceTips {
    /// Maʿrūf and majhūl mixed up on a muḍāriʿ, either way round: the cell for
    /// each form and verb type, the same in every mood. The two lafīf types have
    /// no engine, so no words, and their cells are none.
    ///
    ///     يَكْتُبُ · يُكْتَبُ      Form I sālim     voicePrefixDamma
    ///     يُكْتِبُ · يُكْتَبُ      Form IV sālim    voiceBeforeTheLastLetter
    ///     يُسَمُّونَ · يُسَمَّوْنَ   Form II nāqiṣ    none for هُمْ
    ///
    /// Used by: mixedUpCell(on:).
    static let mixedUpInMudari: [VerbForm: [VerbType: TipCell]] = [
        .i: [
            .salim:       .tip(.voicePrefixDamma),
            .mahmuz:      .tip(.voicePrefixDamma),
            .mudaaf:      .tip(.voicePrefixDamma),
            .mithalWaw:   .tip(.voicePrefixDamma),
            .mithalYa:    .tip(.voicePrefixDamma),
            .ajwafWaw:    .tip(.voicePrefixDamma),
            .ajwafYa:     .tip(.voicePrefixDamma),
            .naqisWaw:    .tip(.voicePrefixDamma),
            .naqisYa:     .tip(.voicePrefixDamma),
            .lafifMafruq: .noTip,
            .lafifMaqrun: .noTip,
        ],
        .ii: [
            .salim:       .tip(.voiceBeforeTheLastLetter),
            .mahmuz:      .tip(.voiceBeforeTheLastLetter),
            .mudaaf:      .tip(.voiceBeforeTheLastLetter),
            .mithalWaw:   .tip(.voiceBeforeTheLastLetter),
            .mithalYa:    .tip(.voiceBeforeTheLastLetter),
            .ajwafWaw:    .tip(.voiceBeforeTheLastLetter),
            .ajwafYa:     .tip(.voiceBeforeTheLastLetter),
            .naqisWaw:    .byPronoun(defectiveInFormsIIToIVInMudari),
            .naqisYa:     .byPronoun(defectiveInFormsIIToIVInMudari),
            .lafifMafruq: .noTip,
            .lafifMaqrun: .noTip,
        ],
        .iii: [
            .salim:       .tip(.voiceBeforeTheLastLetter),
            .mahmuz:      .tip(.voiceBeforeTheLastLetter),
            .mudaaf:      .byPronoun(doubledFormIIIInMudari),
            .mithalWaw:   .tip(.voiceBeforeTheLastLetter),
            .mithalYa:    .tip(.voiceBeforeTheLastLetter),
            .ajwafWaw:    .tip(.voiceBeforeTheLastLetter),
            .ajwafYa:     .tip(.voiceBeforeTheLastLetter),
            .naqisWaw:    .byPronoun(defectiveInFormsIIToIVInMudari),
            .naqisYa:     .byPronoun(defectiveInFormsIIToIVInMudari),
            .lafifMafruq: .noTip,
            .lafifMaqrun: .noTip,
        ],
        .iv: [
            .salim:       .tip(.voiceBeforeTheLastLetter),
            .mahmuz:      .tip(.voiceBeforeTheLastLetter),
            .mudaaf:      .tip(.voiceBeforeTheLastLetter),
            .mithalWaw:   .tip(.voiceBeforeTheLastLetter),
            .mithalYa:    .tip(.voiceBeforeTheLastLetter),
            .ajwafWaw:    .tip(.voiceBeforeTheLastLetter),
            .ajwafYa:     .tip(.voiceBeforeTheLastLetter),
            .naqisWaw:    .byPronoun(defectiveInFormsIIToIVInMudari),
            .naqisYa:     .byPronoun(defectiveInFormsIIToIVInMudari),
            .lafifMafruq: .noTip,
            .lafifMaqrun: .noTip,
        ],
        .v: [
            .salim:       .tip(.voicePrefixDamma),
            .mahmuz:      .tip(.voicePrefixDamma),
            .mudaaf:      .tip(.voicePrefixDamma),
            .mithalWaw:   .tip(.voicePrefixDamma),
            .mithalYa:    .tip(.voicePrefixDamma),
            .ajwafWaw:    .tip(.voicePrefixDamma),
            .ajwafYa:     .tip(.voicePrefixDamma),
            .naqisWaw:    .tip(.voicePrefixDamma),
            .naqisYa:     .tip(.voicePrefixDamma),
            .lafifMafruq: .noTip,
            .lafifMaqrun: .noTip,
        ],
        .vi: [
            .salim:       .tip(.voicePrefixDamma),
            .mahmuz:      .tip(.voicePrefixDamma),
            .mudaaf:      .tip(.voicePrefixDamma),
            .mithalWaw:   .tip(.voicePrefixDamma),
            .mithalYa:    .tip(.voicePrefixDamma),
            .ajwafWaw:    .tip(.voicePrefixDamma),
            .ajwafYa:     .tip(.voicePrefixDamma),
            .naqisWaw:    .tip(.voicePrefixDamma),
            .naqisYa:     .tip(.voicePrefixDamma),
            .lafifMafruq: .noTip,
            .lafifMaqrun: .noTip,
        ],
        // Form VII has no majhūl: its maʿrūf words land here.
        .vii: [
            .salim:       .tip(.voicePrefixDamma),
            .mahmuz:      .tip(.voicePrefixDamma),
            .mudaaf:      .tip(.voicePrefixDamma),
            .mithalWaw:   .tip(.voicePrefixDamma),
            .mithalYa:    .tip(.voicePrefixDamma),
            .ajwafWaw:    .tip(.voicePrefixDamma),
            .ajwafYa:     .tip(.voicePrefixDamma),
            .naqisWaw:    .tip(.voicePrefixDamma),
            .naqisYa:     .tip(.voicePrefixDamma),
            .lafifMafruq: .noTip,
            .lafifMaqrun: .noTip,
        ],
        .viii: [
            .salim:       .tip(.voicePrefixDamma),
            .mahmuz:      .tip(.voicePrefixDamma),
            .mudaaf:      .tip(.voicePrefixDamma),
            .mithalWaw:   .tip(.voicePrefixDamma),
            .mithalYa:    .tip(.voicePrefixDamma),
            .ajwafWaw:    .tip(.voicePrefixDamma),
            .ajwafYa:     .tip(.voicePrefixDamma),
            .naqisWaw:    .tip(.voicePrefixDamma),
            .naqisYa:     .tip(.voicePrefixDamma),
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
            .salim:       .tip(.voicePrefixDamma),
            .mahmuz:      .tip(.voicePrefixDamma),
            .mudaaf:      .tip(.voicePrefixDamma),
            .mithalWaw:   .tip(.voicePrefixDamma),
            .mithalYa:    .tip(.voicePrefixDamma),
            .ajwafWaw:    .tip(.voicePrefixDamma),
            .ajwafYa:     .tip(.voicePrefixDamma),
            .naqisWaw:    .tip(.voicePrefixDamma),
            .naqisYa:     .tip(.voicePrefixDamma),
            .lafifMafruq: .noTip,
            .lafifMaqrun: .noTip,
        ],
    ]

    /// Nāqiṣ in Forms II, III and IV: هُمْ and أَنْتُمْ take a ḍamma before their ending
    /// in the maʿrūf, يُسَمُّونَ · يُسَمَّوْنَ, so they have no tip; every other pronoun
    /// has the kasra and the fatḥa, يُسَمِّي · يُسَمَّى.
    ///
    /// Used by: mixedUpInMudari.
    static let defectiveInFormsIIToIVInMudari = TipsByPronoun(
        p3ms: .voiceBeforeTheLastLetter, p3md: .voiceBeforeTheLastLetter, p3mp: nil,
        p3fs: .voiceBeforeTheLastLetter, p3fd: .voiceBeforeTheLastLetter, p3fp: .voiceBeforeTheLastLetter,
        p2ms: .voiceBeforeTheLastLetter, p2md: .voiceBeforeTheLastLetter, p2mp: nil,
        p2fs: .voiceBeforeTheLastLetter, p2fd: .voiceBeforeTheLastLetter, p2fp: .voiceBeforeTheLastLetter,
        p1s: .voiceBeforeTheLastLetter, p1p: .voiceBeforeTheLastLetter)

    /// Form III muḍāʿaf: every pronoun but the two of nūn al-niswa is written the same
    /// in both voices, يُرَادُّ, so they have no tip; هُنَّ and أَنْتُنَّ unfold,
    /// يُرَادِدْنَ · يُرَادَدْنَ.
    ///
    /// Used by: mixedUpInMudari.
    static let doubledFormIIIInMudari = TipsByPronoun(
        p3ms: nil, p3md: nil, p3mp: nil,
        p3fs: nil, p3fd: nil, p3fp: .voiceBeforeTheLastLetter,
        p2ms: nil, p2md: nil, p2mp: nil,
        p2fs: nil, p2fd: nil, p2fp: .voiceBeforeTheLastLetter,
        p1s: nil, p1p: nil)
}
