// The Which derivative it is grid for the maṣdar and a participle mixed up: one cell for every form and verb type.

import SarfCore

// CHOICE: a dictionary written out in full, not a switch, so the grid reads as the
// table it is; a missing cell compiles, and the cell check fails on it.
extension DerivedKindTips {
    // FUTURE FIX, a Form I maṣdar tip for ajwaf and nāqiṣ: their four cells are none until a
    // sentence true of their maṣdars is written.
    /// The maṣdar and either participle mixed up, either way round: the cell for
    /// each form and verb type. A cell no word of the lexicon reaches is none.
    ///
    ///     كِتَابَة said ism fāʿil       Form I · sālim      derivedKindFormIMasdar
    ///     مُكَاتَبَة said ism mafʿūl    Form III · sālim    derivedKindFormIIIMasdar
    ///     تَكْتِيب said ism fāʿil       Form II · sālim     derivedKindParticiplesOpenWithMu
    ///
    /// Used by: mixedUpCell(_:_:on:); DerivedKindTipGridTests and DerivedKindTipReport.
    static let masdarAndParticipleMixedUp: [VerbForm: [VerbType: TipCell]] = [
        .i: [
            .salim:        .tip(.derivedKindFormIMasdar),
            .mahmuz:       .tip(.derivedKindFormIMasdar),
            .mudaaf:       .tip(.derivedKindFormIMasdar),
            .mithalWaw:    .tip(.derivedKindFormIMasdar),
            .mithalYa:     .tip(.derivedKindFormIMasdar),
            .ajwafWaw:     .noTip,
            .ajwafYa:      .noTip,
            .naqisWaw:     .noTip,
            .naqisYa:      .noTip,
            .lafifMafruq:  .noTip,
            .lafifMaqrun:  .noTip,
        ],
        .ii: [
            .salim:        .tip(.derivedKindParticiplesOpenWithMu),
            .mahmuz:       .tip(.derivedKindParticiplesOpenWithMu),
            .mudaaf:       .tip(.derivedKindParticiplesOpenWithMu),
            .mithalWaw:    .tip(.derivedKindParticiplesOpenWithMu),
            .mithalYa:     .tip(.derivedKindParticiplesOpenWithMu),
            .ajwafWaw:     .tip(.derivedKindParticiplesOpenWithMu),
            .ajwafYa:      .tip(.derivedKindParticiplesOpenWithMu),
            .naqisWaw:     .tip(.derivedKindParticiplesOpenWithMu),
            .naqisYa:      .tip(.derivedKindParticiplesOpenWithMu),
            .lafifMafruq:  .noTip,
            .lafifMaqrun:  .noTip,
        ],
        .iii: [
            .salim:        .tip(.derivedKindFormIIIMasdar),
            .mahmuz:       .tip(.derivedKindFormIIIMasdar),
            .mudaaf:       .tip(.derivedKindFormIIIMasdar),
            .mithalWaw:    .tip(.derivedKindFormIIIMasdar),
            .mithalYa:     .tip(.derivedKindFormIIIMasdar),
            .ajwafWaw:     .tip(.derivedKindFormIIIMasdar),
            .ajwafYa:      .tip(.derivedKindFormIIIMasdar),
            .naqisWaw:     .tip(.derivedKindFormIIIMasdar),
            .naqisYa:      .tip(.derivedKindFormIIIMasdar),
            .lafifMafruq:  .noTip,
            .lafifMaqrun:  .noTip,
        ],
        .iv: [
            .salim:        .tip(.derivedKindParticiplesOpenWithMu),
            .mahmuz:       .tip(.derivedKindParticiplesOpenWithMu),
            .mudaaf:       .tip(.derivedKindParticiplesOpenWithMu),
            .mithalWaw:    .tip(.derivedKindParticiplesOpenWithMu),
            .mithalYa:     .tip(.derivedKindParticiplesOpenWithMu),
            .ajwafWaw:     .tip(.derivedKindParticiplesOpenWithMu),
            .ajwafYa:      .tip(.derivedKindParticiplesOpenWithMu),
            .naqisWaw:     .tip(.derivedKindParticiplesOpenWithMu),
            .naqisYa:      .tip(.derivedKindParticiplesOpenWithMu),
            .lafifMafruq:  .noTip,
            .lafifMaqrun:  .noTip,
        ],
        .v: [
            .salim:        .tip(.derivedKindParticiplesOpenWithMu),
            .mahmuz:       .tip(.derivedKindParticiplesOpenWithMu),
            .mudaaf:       .tip(.derivedKindParticiplesOpenWithMu),
            .mithalWaw:    .tip(.derivedKindParticiplesOpenWithMu),
            .mithalYa:     .tip(.derivedKindParticiplesOpenWithMu),
            .ajwafWaw:     .tip(.derivedKindParticiplesOpenWithMu),
            .ajwafYa:      .tip(.derivedKindParticiplesOpenWithMu),
            .naqisWaw:     .tip(.derivedKindParticiplesOpenWithMu),
            .naqisYa:      .tip(.derivedKindParticiplesOpenWithMu),
            .lafifMafruq:  .noTip,
            .lafifMaqrun:  .noTip,
        ],
        .vi: [
            .salim:        .tip(.derivedKindParticiplesOpenWithMu),
            .mahmuz:       .tip(.derivedKindParticiplesOpenWithMu),
            .mudaaf:       .tip(.derivedKindParticiplesOpenWithMu),
            .mithalWaw:    .tip(.derivedKindParticiplesOpenWithMu),
            .mithalYa:     .tip(.derivedKindParticiplesOpenWithMu),
            .ajwafWaw:     .tip(.derivedKindParticiplesOpenWithMu),
            .ajwafYa:      .tip(.derivedKindParticiplesOpenWithMu),
            .naqisWaw:     .tip(.derivedKindParticiplesOpenWithMu),
            .naqisYa:      .tip(.derivedKindParticiplesOpenWithMu),
            .lafifMafruq:  .noTip,
            .lafifMaqrun:  .noTip,
        ],
        .vii: [
            .salim:        .tip(.derivedKindParticiplesOpenWithMu),
            .mahmuz:       .noTip,
            .mudaaf:       .tip(.derivedKindParticiplesOpenWithMu),
            .mithalWaw:    .noTip,
            .mithalYa:     .noTip,
            .ajwafWaw:     .tip(.derivedKindParticiplesOpenWithMu),
            .ajwafYa:      .tip(.derivedKindParticiplesOpenWithMu),
            .naqisWaw:     .tip(.derivedKindParticiplesOpenWithMu),
            .naqisYa:      .tip(.derivedKindParticiplesOpenWithMu),
            .lafifMafruq:  .noTip,
            .lafifMaqrun:  .noTip,
        ],
        .viii: [
            .salim:        .tip(.derivedKindParticiplesOpenWithMu),
            .mahmuz:       .tip(.derivedKindParticiplesOpenWithMu),
            .mudaaf:       .tip(.derivedKindParticiplesOpenWithMu),
            .mithalWaw:    .tip(.derivedKindParticiplesOpenWithMu),
            .mithalYa:     .noTip,
            .ajwafWaw:     .noTip,
            .ajwafYa:      .tip(.derivedKindParticiplesOpenWithMu),
            .naqisWaw:     .tip(.derivedKindParticiplesOpenWithMu),
            .naqisYa:      .tip(.derivedKindParticiplesOpenWithMu),
            .lafifMafruq:  .noTip,
            .lafifMaqrun:  .noTip,
        ],
        .ix: [
            .salim:        .noTip,
            .mahmuz:       .noTip,
            .mudaaf:       .noTip,
            .mithalWaw:    .noTip,
            .mithalYa:     .noTip,
            .ajwafWaw:     .noTip,
            .ajwafYa:      .noTip,
            .naqisWaw:     .noTip,
            .naqisYa:      .noTip,
            .lafifMafruq:  .noTip,
            .lafifMaqrun:  .noTip,
        ],
        .x: [
            .salim:        .tip(.derivedKindParticiplesOpenWithMu),
            .mahmuz:       .tip(.derivedKindParticiplesOpenWithMu),
            .mudaaf:       .tip(.derivedKindParticiplesOpenWithMu),
            .mithalWaw:    .tip(.derivedKindParticiplesOpenWithMu),
            .mithalYa:     .tip(.derivedKindParticiplesOpenWithMu),
            .ajwafWaw:     .tip(.derivedKindParticiplesOpenWithMu),
            .ajwafYa:      .tip(.derivedKindParticiplesOpenWithMu),
            .naqisWaw:     .tip(.derivedKindParticiplesOpenWithMu),
            .naqisYa:      .tip(.derivedKindParticiplesOpenWithMu),
            .lafifMafruq:  .noTip,
            .lafifMaqrun:  .noTip,
        ],
    ]
}
