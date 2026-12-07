// The Form grid for the muḍāriʿ: the form it was and its verb type, the cell naming that form's sign.

import SarfCore

// CHOICE: a dictionary written out in full, not a switch, so the grid reads as the
// table it is; a missing cell compiles, and the cell check in FormTipGridTests fails on it.
extension FormTips {
    /// Another form said for a muḍāriʿ: the cell for the form it was and each verb
    /// type. Form IX and the two lafīf types have no engine words, so their cells
    /// are none.
    ///
    ///     يُكْتِبُ, I picked       Form IV · sālim          formIOrIVInMudari
    ///     يُقَاوِلُ, IV picked     Form III · ajwaf         formIIIOrVIHollowInMudari
    ///     يَنْكَسِرُ, VIII picked  Form VII · sālim         formVIIInMudari
    ///
    /// Used by: wrongFormCell(on:); FormTipGridTests and FormTipReport, which walk every real word.
    static let wrongFormInMudari: [VerbForm: [VerbType: TipCell]] = [
        .i: [
            .salim:        .tip(.formIOrIVInMudari),
            .mahmuz:       .tip(.formIOrIVInMudari),
            .mudaaf:       .tip(.formDoubledShadda),
            .mithalWaw:    .tip(.formIOrIVInMudari),
            .mithalYa:     .tip(.formIOrIVInMudari),
            .ajwafWaw:     .tip(.formIOrIVInMudari),
            .ajwafYa:      .tip(.formIOrIVInMudari),
            .naqisWaw:     .tip(.formIOrIVInMudari),
            .naqisYa:      .tip(.formIOrIVInMudari),
            .lafifMafruq:  .noTip,
            .lafifMaqrun:  .noTip,
        ],
        .ii: [
            .salim:        .tip(.formIIOrVInMudari),
            .mahmuz:       .tip(.formIIOrVInMudari),
            .mudaaf:       .tip(.formDoubledShadda),
            .mithalWaw:    .tip(.formIIOrVInMudari),
            .mithalYa:     .tip(.formIIOrVInMudari),
            .ajwafWaw:     .tip(.formIIOrVInMudari),
            .ajwafYa:      .tip(.formIIOrVInMudari),
            .naqisWaw:     .tip(.formIIOrVInMudari),
            .naqisYa:      .tip(.formIIOrVInMudari),
            .lafifMafruq:  .noTip,
            .lafifMaqrun:  .noTip,
        ],
        .iii: [
            .salim:        .tip(.formIIIOrVIInMudari),
            .mahmuz:       .tip(.formIIIOrVIInMudari),
            .mudaaf:       .tip(.formIIIOrVIInMudari),
            .mithalWaw:    .tip(.formIIIOrVIInMudari),
            .mithalYa:     .tip(.formIIIOrVIInMudari),
            .ajwafWaw:     .tip(.formIIIOrVIHollowInMudari),
            .ajwafYa:      .tip(.formIIIOrVIHollowInMudari),
            .naqisWaw:     .tip(.formIIIOrVIInMudari),
            .naqisYa:      .tip(.formIIIOrVIInMudari),
            .lafifMafruq:  .noTip,
            .lafifMaqrun:  .noTip,
        ],
        .iv: [
            .salim:        .tip(.formIOrIVInMudari),
            .mahmuz:       .tip(.formIOrIVInMudari),
            .mudaaf:       .tip(.formDoubledShadda),
            .mithalWaw:    .tip(.formIOrIVInMudari),
            .mithalYa:     .tip(.formIOrIVInMudari),
            .ajwafWaw:     .tip(.formIOrIVInMudari),
            .ajwafYa:      .tip(.formIOrIVInMudari),
            .naqisWaw:     .tip(.formIOrIVInMudari),
            .naqisYa:      .tip(.formIOrIVInMudari),
            .lafifMafruq:  .noTip,
            .lafifMaqrun:  .noTip,
        ],
        .v: [
            .salim:        .tip(.formIIOrVInMudari),
            .mahmuz:       .tip(.formIIOrVInMudari),
            .mudaaf:       .tip(.formIIOrVInMudari),
            .mithalWaw:    .tip(.formIIOrVInMudari),
            .mithalYa:     .tip(.formIIOrVInMudari),
            .ajwafWaw:     .tip(.formIIOrVInMudari),
            .ajwafYa:      .tip(.formIIOrVInMudari),
            .naqisWaw:     .tip(.formIIOrVInMudari),
            .naqisYa:      .tip(.formIIOrVInMudari),
            .lafifMafruq:  .noTip,
            .lafifMaqrun:  .noTip,
        ],
        .vi: [
            .salim:        .tip(.formIIIOrVIInMudari),
            .mahmuz:       .tip(.formIIIOrVIInMudari),
            .mudaaf:       .tip(.formIIIOrVIInMudari),
            .mithalWaw:    .tip(.formIIIOrVIInMudari),
            .mithalYa:     .tip(.formIIIOrVIInMudari),
            .ajwafWaw:     .tip(.formIIIOrVIHollowInMudari),
            .ajwafYa:      .tip(.formIIIOrVIHollowInMudari),
            .naqisWaw:     .tip(.formIIIOrVIInMudari),
            .naqisYa:      .tip(.formIIIOrVIInMudari),
            .lafifMafruq:  .noTip,
            .lafifMaqrun:  .noTip,
        ],
        .vii: [
            .salim:        .tip(.formVIIInMudari),
            .mahmuz:       .tip(.formVIIInMudari),
            .mudaaf:       .tip(.formVIIInMudari),
            .mithalWaw:    .tip(.formVIIInMudari),
            .mithalYa:     .tip(.formVIIInMudari),
            .ajwafWaw:     .tip(.formVIIInMudari),
            .ajwafYa:      .tip(.formVIIInMudari),
            .naqisWaw:     .tip(.formVIIInMudari),
            .naqisYa:      .tip(.formVIIInMudari),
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
