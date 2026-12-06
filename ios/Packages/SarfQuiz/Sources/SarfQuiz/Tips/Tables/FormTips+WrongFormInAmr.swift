// The Form grid for the amr: the form it was and its verb type, the cell naming that form's sign.

import SarfCore

// CHOICE: a dictionary written out in full, not a switch, so the grid reads as the
// table it is; a missing cell compiles, and the cell check in FormTipGridTests fails on it.
extension FormTips {
    /// Another form said for a amr: the cell for the form it was and each verb
    /// type. Form IX and the two lafīf types have no engine words, so their cells
    /// are none.
    ///
    ///     اُكْتُبْ, IV picked      Form I · sālim           formIInAmr
    ///     مُدَّ, II picked         Form I · muḍāʿaf         formDoubledShadda
    ///     آخِذْ, IV picked         Form III · mahmūz        formIIIOrIVHamzaFirst
    ///
    /// Used by: wrongFormCell(on:); FormTipGridTests and FormTipReport, which walk every real word.
    static let wrongFormInAmr: [VerbForm: [VerbType: TipCell]] = [
        .i: [
            .salim:        .tip(.formIInAmr),
            .mahmuz:       .tip(.formIInAmr),
            .mudaaf:       .tip(.formDoubledShadda),
            .mithalWaw:    .tip(.formIInAmr),
            .mithalYa:     .tip(.formIInAmr),
            .ajwafWaw:     .tip(.formIInAmr),
            .ajwafYa:      .tip(.formIInAmr),
            .naqisWaw:     .tip(.formIInAmr),
            .naqisYa:      .tip(.formIInAmr),
            .lafifMafruq:  .noTip,
            .lafifMaqrun:  .noTip,
        ],
        .ii: [
            .salim:        .tip(.formIIOrV),
            .mahmuz:       .tip(.formIIOrV),
            .mudaaf:       .tip(.formDoubledShadda),
            .mithalWaw:    .tip(.formIIOrV),
            .mithalYa:     .tip(.formIIOrV),
            .ajwafWaw:     .tip(.formIIOrV),
            .ajwafYa:      .tip(.formIIOrV),
            .naqisWaw:     .tip(.formIIOrV),
            .naqisYa:      .tip(.formIIOrV),
            .lafifMafruq:  .noTip,
            .lafifMaqrun:  .noTip,
        ],
        .iii: [
            .salim:        .tip(.formIIIOrVI),
            .mahmuz:       .tip(.formIIIOrIVHamzaFirst),
            .mudaaf:       .tip(.formIIIOrVI),
            .mithalWaw:    .tip(.formIIIOrVI),
            .mithalYa:     .tip(.formIIIOrVI),
            .ajwafWaw:     .tip(.formIIIOrVIHollow),
            .ajwafYa:      .tip(.formIIIOrVIHollow),
            .naqisWaw:     .tip(.formIIIOrVI),
            .naqisYa:      .tip(.formIIIOrVI),
            .lafifMafruq:  .noTip,
            .lafifMaqrun:  .noTip,
        ],
        .iv: [
            .salim:        .tip(.formIVHamzaInFront),
            .mahmuz:       .tip(.formIVHamzaInFront),
            .mudaaf:       .tip(.formIVHamzaInFront),
            .mithalWaw:    .tip(.formIVHamzaInFront),
            .mithalYa:     .tip(.formIVHamzaInFront),
            .ajwafWaw:     .tip(.formIVHamzaInFront),
            .ajwafYa:      .tip(.formIVHamzaInFront),
            .naqisWaw:     .tip(.formIVHamzaInFront),
            .naqisYa:      .tip(.formIVHamzaInFront),
            .lafifMafruq:  .noTip,
            .lafifMaqrun:  .noTip,
        ],
        .v: [
            .salim:        .tip(.formIIOrV),
            .mahmuz:       .tip(.formIIOrV),
            .mudaaf:       .tip(.formIIOrV),
            .mithalWaw:    .tip(.formIIOrV),
            .mithalYa:     .tip(.formIIOrV),
            .ajwafWaw:     .tip(.formIIOrV),
            .ajwafYa:      .tip(.formIIOrV),
            .naqisWaw:     .tip(.formIIOrV),
            .naqisYa:      .tip(.formIIOrV),
            .lafifMafruq:  .noTip,
            .lafifMaqrun:  .noTip,
        ],
        .vi: [
            .salim:        .tip(.formIIIOrVI),
            .mahmuz:       .tip(.formIIIOrVI),
            .mudaaf:       .tip(.formIIIOrVI),
            .mithalWaw:    .tip(.formIIIOrVI),
            .mithalYa:     .tip(.formIIIOrVI),
            .ajwafWaw:     .tip(.formIIIOrVIHollow),
            .ajwafYa:      .tip(.formIIIOrVIHollow),
            .naqisWaw:     .tip(.formIIIOrVI),
            .naqisYa:      .tip(.formIIIOrVI),
            .lafifMafruq:  .noTip,
            .lafifMaqrun:  .noTip,
        ],
        .vii: [
            .salim:        .tip(.formVII),
            .mahmuz:       .tip(.formVII),
            .mudaaf:       .tip(.formVII),
            .mithalWaw:    .tip(.formVII),
            .mithalYa:     .tip(.formVII),
            .ajwafWaw:     .tip(.formVII),
            .ajwafYa:      .tip(.formVII),
            .naqisWaw:     .tip(.formVII),
            .naqisYa:      .tip(.formVII),
            .lafifMafruq:  .noTip,
            .lafifMaqrun:  .noTip,
        ],
        .viii: [
            .salim:        .tip(.formVIII),
            .mahmuz:       .tip(.formVIII),
            .mudaaf:       .tip(.formVIII),
            .mithalWaw:    .tip(.formVIIIAssimilated),
            .mithalYa:     .tip(.formVIIIAssimilated),
            .ajwafWaw:     .tip(.formVIII),
            .ajwafYa:      .tip(.formVIII),
            .naqisWaw:     .tip(.formVIII),
            .naqisYa:      .tip(.formVIII),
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
            .salim:        .tip(.formX),
            .mahmuz:       .tip(.formX),
            .mudaaf:       .tip(.formX),
            .mithalWaw:    .tip(.formX),
            .mithalYa:     .tip(.formX),
            .ajwafWaw:     .tip(.formX),
            .ajwafYa:      .tip(.formX),
            .naqisWaw:     .tip(.formX),
            .naqisYa:      .tip(.formX),
            .lafifMafruq:  .noTip,
            .lafifMaqrun:  .noTip,
        ],
    ]
}
