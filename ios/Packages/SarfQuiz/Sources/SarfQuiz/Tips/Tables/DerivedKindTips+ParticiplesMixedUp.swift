// The Which derivative it is grid for the two participles mixed up: one cell for every form and verb type.

import SarfCore

// CHOICE: a dictionary written out in full, not a switch, so the grid reads as the
// table it is; a missing cell compiles, and the cell check fails on it.
extension DerivedKindTips {
    /// Ism fāʿil and ism mafʿūl mixed up, either way round: the cell for each
    /// form and verb type. A cell no word of the lexicon reaches is none, and so
    /// is one whose participles are spelt alike.
    ///
    ///     كَاتِب said ism mafʿūl       Form I · sālim      derivedKindFormIParticiples
    ///     مُكْرَم said ism fāʿil       Form IV · sālim     derivedKindKasraOrFatha
    ///     مُقِيل said ism mafʿūl       Form IV · ajwaf     derivedKindHollowYaOrAlif
    ///
    /// Used by: mixedUpCell(_:_:on:); DerivedKindTipGridTests and DerivedKindTipReport.
    static let participlesMixedUp: [VerbForm: [VerbType: TipCell]] = [
        .i: [
            .salim:        .tip(.derivedKindFormIParticiples),
            .mahmuz:       .tip(.derivedKindFormIParticiples),
            .mudaaf:       .tip(.derivedKindFormIParticiples),
            .mithalWaw:    .tip(.derivedKindFormIParticiples),
            .mithalYa:     .tip(.derivedKindFormIParticiples),
            .ajwafWaw:     .tip(.derivedKindFormIParticiples),
            .ajwafYa:      .tip(.derivedKindFormIParticiples),
            .naqisWaw:     .tip(.derivedKindFormIParticiples),
            .naqisYa:      .tip(.derivedKindFormIParticiples),
            .lafifMafruq:  .noTip,
            .lafifMaqrun:  .noTip,
        ],
        .ii: [
            .salim:        .tip(.derivedKindKasraOrFatha),
            .mahmuz:       .tip(.derivedKindKasraOrFatha),
            .mudaaf:       .tip(.derivedKindKasraOrFatha),
            .mithalWaw:    .tip(.derivedKindKasraOrFatha),
            .mithalYa:     .tip(.derivedKindKasraOrFatha),
            .ajwafWaw:     .tip(.derivedKindKasraOrFatha),
            .ajwafYa:      .tip(.derivedKindKasraOrFatha),
            .naqisWaw:     .tip(.derivedKindKasraOrFatha),
            .naqisYa:      .tip(.derivedKindKasraOrFatha),
            .lafifMafruq:  .noTip,
            .lafifMaqrun:  .noTip,
        ],
        .iii: [
            .salim:        .tip(.derivedKindKasraOrFatha),
            .mahmuz:       .tip(.derivedKindKasraOrFatha),
            .mudaaf:       .noTip,
            .mithalWaw:    .tip(.derivedKindKasraOrFatha),
            .mithalYa:     .tip(.derivedKindKasraOrFatha),
            .ajwafWaw:     .tip(.derivedKindKasraOrFatha),
            .ajwafYa:      .tip(.derivedKindKasraOrFatha),
            .naqisWaw:     .tip(.derivedKindKasraOrFatha),
            .naqisYa:      .tip(.derivedKindKasraOrFatha),
            .lafifMafruq:  .noTip,
            .lafifMaqrun:  .noTip,
        ],
        .iv: [
            .salim:        .tip(.derivedKindKasraOrFatha),
            .mahmuz:       .tip(.derivedKindKasraOrFatha),
            .mudaaf:       .tip(.derivedKindKasraOrFatha),
            .mithalWaw:    .tip(.derivedKindKasraOrFatha),
            .mithalYa:     .tip(.derivedKindKasraOrFatha),
            .ajwafWaw:     .tip(.derivedKindHollowYaOrAlif),
            .ajwafYa:      .tip(.derivedKindHollowYaOrAlif),
            .naqisWaw:     .tip(.derivedKindKasraOrFatha),
            .naqisYa:      .tip(.derivedKindKasraOrFatha),
            .lafifMafruq:  .noTip,
            .lafifMaqrun:  .noTip,
        ],
        .v: [
            .salim:        .tip(.derivedKindKasraOrFatha),
            .mahmuz:       .tip(.derivedKindKasraOrFatha),
            .mudaaf:       .tip(.derivedKindKasraOrFatha),
            .mithalWaw:    .tip(.derivedKindKasraOrFatha),
            .mithalYa:     .tip(.derivedKindKasraOrFatha),
            .ajwafWaw:     .tip(.derivedKindKasraOrFatha),
            .ajwafYa:      .tip(.derivedKindKasraOrFatha),
            .naqisWaw:     .tip(.derivedKindKasraOrFatha),
            .naqisYa:      .tip(.derivedKindKasraOrFatha),
            .lafifMafruq:  .noTip,
            .lafifMaqrun:  .noTip,
        ],
        .vi: [
            .salim:        .tip(.derivedKindKasraOrFatha),
            .mahmuz:       .tip(.derivedKindKasraOrFatha),
            .mudaaf:       .noTip,
            .mithalWaw:    .tip(.derivedKindKasraOrFatha),
            .mithalYa:     .tip(.derivedKindKasraOrFatha),
            .ajwafWaw:     .tip(.derivedKindKasraOrFatha),
            .ajwafYa:      .tip(.derivedKindKasraOrFatha),
            .naqisWaw:     .tip(.derivedKindKasraOrFatha),
            .naqisYa:      .tip(.derivedKindKasraOrFatha),
            .lafifMafruq:  .noTip,
            .lafifMaqrun:  .noTip,
        ],
        .vii: [
            .salim:        .tip(.derivedKindKasraOrFatha),
            .mahmuz:       .noTip,
            .mudaaf:       .noTip,
            .mithalWaw:    .noTip,
            .mithalYa:     .noTip,
            .ajwafWaw:     .noTip,
            .ajwafYa:      .noTip,
            .naqisWaw:     .tip(.derivedKindKasraOrFatha),
            .naqisYa:      .tip(.derivedKindKasraOrFatha),
            .lafifMafruq:  .noTip,
            .lafifMaqrun:  .noTip,
        ],
        .viii: [
            .salim:        .tip(.derivedKindKasraOrFatha),
            .mahmuz:       .tip(.derivedKindKasraOrFatha),
            .mudaaf:       .noTip,
            .mithalWaw:    .tip(.derivedKindKasraOrFatha),
            .mithalYa:     .noTip,
            .ajwafWaw:     .noTip,
            .ajwafYa:      .noTip,
            .naqisWaw:     .tip(.derivedKindKasraOrFatha),
            .naqisYa:      .tip(.derivedKindKasraOrFatha),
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
            .salim:        .tip(.derivedKindKasraOrFatha),
            .mahmuz:       .tip(.derivedKindKasraOrFatha),
            .mudaaf:       .tip(.derivedKindKasraOrFatha),
            .mithalWaw:    .tip(.derivedKindKasraOrFatha),
            .mithalYa:     .tip(.derivedKindKasraOrFatha),
            .ajwafWaw:     .tip(.derivedKindHollowYaOrAlif),
            .ajwafYa:      .tip(.derivedKindHollowYaOrAlif),
            .naqisWaw:     .tip(.derivedKindKasraOrFatha),
            .naqisYa:      .tip(.derivedKindKasraOrFatha),
            .lafifMafruq:  .noTip,
            .lafifMaqrun:  .noTip,
        ],
    ]
}
