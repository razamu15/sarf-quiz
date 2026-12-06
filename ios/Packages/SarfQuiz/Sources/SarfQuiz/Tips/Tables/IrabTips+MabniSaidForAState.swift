// The Iʿrāb grid for mabnī said for a muḍāriʿ that takes iʿrāb: one cell for each pronoun and verb type.

import SarfCore

// CHOICE: a dictionary written out in full, not a switch, so the grid reads as the
// table it is; a missing cell compiles, and the cell check in IrabTipGridTests fails on it.
extension IrabTips {
    /// Mabnī said for a muḍāriʿ that takes iʿrāb: the cell for each of its twelve
    /// pronouns and every verb type. The cells are none where the letters also
    /// spell هُنَّ or أَنْتُنَّ, and for the two lafīf types, which have no engine.
    ///
    ///     يَكْتُبُ said mabnī         هُوَ · sālim         irabMudariTakesIrab
    ///     تَرْمِينَ said mabnī        أَنْتِ · nāqiṣ yāʾ    none: it is أَنْتُنَّ too
    ///
    /// Used by: cell(for:); IrabTipGridTests and IrabTipReport, which walk every real word.
    static let mabniSaidForAState: [PronounSlot: [VerbType: TipCell]] = [
        .p3ms: [
            .salim:       .tip(.irabMudariTakesIrab),
            .mahmuz:      .tip(.irabMudariTakesIrab),
            .mudaaf:      .tip(.irabMudariTakesIrab),
            .mithalWaw:   .tip(.irabMudariTakesIrab),
            .mithalYa:    .tip(.irabMudariTakesIrab),
            .ajwafWaw:    .tip(.irabMudariTakesIrab),
            .ajwafYa:     .tip(.irabMudariTakesIrab),
            .naqisWaw:    .tip(.irabMudariTakesIrab),
            .naqisYa:     .tip(.irabMudariTakesIrab),
            .lafifMafruq: .noTip,
            .lafifMaqrun: .noTip,
        ],
        .p3md: [
            .salim:       .tip(.irabMudariTakesIrab),
            .mahmuz:      .tip(.irabMudariTakesIrab),
            .mudaaf:      .tip(.irabMudariTakesIrab),
            .mithalWaw:   .tip(.irabMudariTakesIrab),
            .mithalYa:    .tip(.irabMudariTakesIrab),
            .ajwafWaw:    .tip(.irabMudariTakesIrab),
            .ajwafYa:     .tip(.irabMudariTakesIrab),
            .naqisWaw:    .tip(.irabMudariTakesIrab),
            .naqisYa:     .tip(.irabMudariTakesIrab),
            .lafifMafruq: .noTip,
            .lafifMaqrun: .noTip,
        ],
        .p3mp: [
            .salim:       .tip(.irabMudariTakesIrab),
            .mahmuz:      .tip(.irabMudariTakesIrab),
            .mudaaf:      .tip(.irabMudariTakesIrab),
            .mithalWaw:   .tip(.irabMudariTakesIrab),
            .mithalYa:    .tip(.irabMudariTakesIrab),
            .ajwafWaw:    .tip(.irabMudariTakesIrab),
            .ajwafYa:     .tip(.irabMudariTakesIrab),
            .naqisWaw:    .noTip,  // يَدْعُونَ is هُنَّ too
            .naqisYa:     .tip(.irabMudariTakesIrab),
            .lafifMafruq: .noTip,
            .lafifMaqrun: .noTip,
        ],
        .p3fs: [
            .salim:       .tip(.irabMudariTakesIrab),
            .mahmuz:      .tip(.irabMudariTakesIrab),
            .mudaaf:      .tip(.irabMudariTakesIrab),
            .mithalWaw:   .tip(.irabMudariTakesIrab),
            .mithalYa:    .tip(.irabMudariTakesIrab),
            .ajwafWaw:    .tip(.irabMudariTakesIrab),
            .ajwafYa:     .tip(.irabMudariTakesIrab),
            .naqisWaw:    .tip(.irabMudariTakesIrab),
            .naqisYa:     .tip(.irabMudariTakesIrab),
            .lafifMafruq: .noTip,
            .lafifMaqrun: .noTip,
        ],
        .p3fd: [
            .salim:       .tip(.irabMudariTakesIrab),
            .mahmuz:      .tip(.irabMudariTakesIrab),
            .mudaaf:      .tip(.irabMudariTakesIrab),
            .mithalWaw:   .tip(.irabMudariTakesIrab),
            .mithalYa:    .tip(.irabMudariTakesIrab),
            .ajwafWaw:    .tip(.irabMudariTakesIrab),
            .ajwafYa:     .tip(.irabMudariTakesIrab),
            .naqisWaw:    .tip(.irabMudariTakesIrab),
            .naqisYa:     .tip(.irabMudariTakesIrab),
            .lafifMafruq: .noTip,
            .lafifMaqrun: .noTip,
        ],
        .p2ms: [
            .salim:       .tip(.irabMudariTakesIrab),
            .mahmuz:      .tip(.irabMudariTakesIrab),
            .mudaaf:      .tip(.irabMudariTakesIrab),
            .mithalWaw:   .tip(.irabMudariTakesIrab),
            .mithalYa:    .tip(.irabMudariTakesIrab),
            .ajwafWaw:    .tip(.irabMudariTakesIrab),
            .ajwafYa:     .tip(.irabMudariTakesIrab),
            .naqisWaw:    .tip(.irabMudariTakesIrab),
            .naqisYa:     .tip(.irabMudariTakesIrab),
            .lafifMafruq: .noTip,
            .lafifMaqrun: .noTip,
        ],
        .p2md: [
            .salim:       .tip(.irabMudariTakesIrab),
            .mahmuz:      .tip(.irabMudariTakesIrab),
            .mudaaf:      .tip(.irabMudariTakesIrab),
            .mithalWaw:   .tip(.irabMudariTakesIrab),
            .mithalYa:    .tip(.irabMudariTakesIrab),
            .ajwafWaw:    .tip(.irabMudariTakesIrab),
            .ajwafYa:     .tip(.irabMudariTakesIrab),
            .naqisWaw:    .tip(.irabMudariTakesIrab),
            .naqisYa:     .tip(.irabMudariTakesIrab),
            .lafifMafruq: .noTip,
            .lafifMaqrun: .noTip,
        ],
        .p2mp: [
            .salim:       .tip(.irabMudariTakesIrab),
            .mahmuz:      .tip(.irabMudariTakesIrab),
            .mudaaf:      .tip(.irabMudariTakesIrab),
            .mithalWaw:   .tip(.irabMudariTakesIrab),
            .mithalYa:    .tip(.irabMudariTakesIrab),
            .ajwafWaw:    .tip(.irabMudariTakesIrab),
            .ajwafYa:     .tip(.irabMudariTakesIrab),
            .naqisWaw:    .noTip,  // تَدْعُونَ is أَنْتُنَّ too
            .naqisYa:     .tip(.irabMudariTakesIrab),
            .lafifMafruq: .noTip,
            .lafifMaqrun: .noTip,
        ],
        .p2fs: [
            .salim:       .tip(.irabMudariTakesIrab),
            .mahmuz:      .tip(.irabMudariTakesIrab),
            .mudaaf:      .tip(.irabMudariTakesIrab),
            .mithalWaw:   .tip(.irabMudariTakesIrab),
            .mithalYa:    .tip(.irabMudariTakesIrab),
            .ajwafWaw:    .tip(.irabMudariTakesIrab),
            .ajwafYa:     .tip(.irabMudariTakesIrab),
            .naqisWaw:    .noTip,  // تُدْعَيْنَ is أَنْتُنَّ too
            .naqisYa:     .noTip,  // تَرْمِينَ is أَنْتُنَّ too
            .lafifMafruq: .noTip,
            .lafifMaqrun: .noTip,
        ],
        .p2fd: [
            .salim:       .tip(.irabMudariTakesIrab),
            .mahmuz:      .tip(.irabMudariTakesIrab),
            .mudaaf:      .tip(.irabMudariTakesIrab),
            .mithalWaw:   .tip(.irabMudariTakesIrab),
            .mithalYa:    .tip(.irabMudariTakesIrab),
            .ajwafWaw:    .tip(.irabMudariTakesIrab),
            .ajwafYa:     .tip(.irabMudariTakesIrab),
            .naqisWaw:    .tip(.irabMudariTakesIrab),
            .naqisYa:     .tip(.irabMudariTakesIrab),
            .lafifMafruq: .noTip,
            .lafifMaqrun: .noTip,
        ],
        .p1s: [
            .salim:       .tip(.irabMudariTakesIrab),
            .mahmuz:      .tip(.irabMudariTakesIrab),
            .mudaaf:      .tip(.irabMudariTakesIrab),
            .mithalWaw:   .tip(.irabMudariTakesIrab),
            .mithalYa:    .tip(.irabMudariTakesIrab),
            .ajwafWaw:    .tip(.irabMudariTakesIrab),
            .ajwafYa:     .tip(.irabMudariTakesIrab),
            .naqisWaw:    .tip(.irabMudariTakesIrab),
            .naqisYa:     .tip(.irabMudariTakesIrab),
            .lafifMafruq: .noTip,
            .lafifMaqrun: .noTip,
        ],
        .p1p: [
            .salim:       .tip(.irabMudariTakesIrab),
            .mahmuz:      .tip(.irabMudariTakesIrab),
            .mudaaf:      .tip(.irabMudariTakesIrab),
            .mithalWaw:   .tip(.irabMudariTakesIrab),
            .mithalYa:    .tip(.irabMudariTakesIrab),
            .ajwafWaw:    .tip(.irabMudariTakesIrab),
            .ajwafYa:     .tip(.irabMudariTakesIrab),
            .naqisWaw:    .tip(.irabMudariTakesIrab),
            .naqisYa:     .tip(.irabMudariTakesIrab),
            .lafifMafruq: .noTip,
            .lafifMaqrun: .noTip,
        ],
    ]
}
