// The Write the word grid for the ending of an amr: one cell for every pronoun and verb type.

import SarfCore

// CHOICE: a dictionary written out in full, not a switch, so the grid reads as the
// table it is; a missing cell compiles, and the cell check fails on it.
extension ProduceTips {
    /// The ending of an amr typed wrongly: the cell for each pronoun and verb
    /// type, in every form and voice. The two lafīf types have no engine, so no
    /// words, and their cells are none.
    ///
    ///     اُكْتُبُ typed for اُكْتُبْ      أَنْتَ · sālim        produceAmrEndsAsMajzum
    ///
    /// Used by: cell(for:); ProduceTipGridTests and ProduceTipReport.
    static let endingInAmr: [PronounSlot: [VerbType: TipCell]] = [
        .p2ms: [
            .salim:        .tip(.produceAmrEndsAsMajzum),
            .mahmuz:       .tip(.produceAmrEndsAsMajzum),
            .mudaaf:       .tip(.produceAmrEndsAsMajzum),
            .mithalWaw:    .tip(.produceAmrEndsAsMajzum),
            .mithalYa:     .tip(.produceAmrEndsAsMajzum),
            .ajwafWaw:     .tip(.produceAmrEndsAsMajzum),
            .ajwafYa:      .tip(.produceAmrEndsAsMajzum),
            .naqisWaw:     .tip(.produceAmrEndsAsMajzum),
            .naqisYa:      .tip(.produceAmrEndsAsMajzum),
            .lafifMafruq:  .noTip,
            .lafifMaqrun:  .noTip,
        ],
        .p2md: [
            .salim:        .tip(.produceAmrEndsAsMajzum),
            .mahmuz:       .tip(.produceAmrEndsAsMajzum),
            .mudaaf:       .tip(.produceAmrEndsAsMajzum),
            .mithalWaw:    .tip(.produceAmrEndsAsMajzum),
            .mithalYa:     .tip(.produceAmrEndsAsMajzum),
            .ajwafWaw:     .tip(.produceAmrEndsAsMajzum),
            .ajwafYa:      .tip(.produceAmrEndsAsMajzum),
            .naqisWaw:     .tip(.produceAmrEndsAsMajzum),
            .naqisYa:      .tip(.produceAmrEndsAsMajzum),
            .lafifMafruq:  .noTip,
            .lafifMaqrun:  .noTip,
        ],
        .p2mp: [
            .salim:        .tip(.produceAmrEndsAsMajzum),
            .mahmuz:       .tip(.produceAmrEndsAsMajzum),
            .mudaaf:       .tip(.produceAmrEndsAsMajzum),
            .mithalWaw:    .tip(.produceAmrEndsAsMajzum),
            .mithalYa:     .tip(.produceAmrEndsAsMajzum),
            .ajwafWaw:     .tip(.produceAmrEndsAsMajzum),
            .ajwafYa:      .tip(.produceAmrEndsAsMajzum),
            .naqisWaw:     .tip(.produceAmrEndsAsMajzum),
            .naqisYa:      .tip(.produceAmrEndsAsMajzum),
            .lafifMafruq:  .noTip,
            .lafifMaqrun:  .noTip,
        ],
        .p2fs: [
            .salim:        .tip(.produceAmrEndsAsMajzum),
            .mahmuz:       .tip(.produceAmrEndsAsMajzum),
            .mudaaf:       .tip(.produceAmrEndsAsMajzum),
            .mithalWaw:    .tip(.produceAmrEndsAsMajzum),
            .mithalYa:     .tip(.produceAmrEndsAsMajzum),
            .ajwafWaw:     .tip(.produceAmrEndsAsMajzum),
            .ajwafYa:      .tip(.produceAmrEndsAsMajzum),
            .naqisWaw:     .tip(.produceAmrEndsAsMajzum),
            .naqisYa:      .tip(.produceAmrEndsAsMajzum),
            .lafifMafruq:  .noTip,
            .lafifMaqrun:  .noTip,
        ],
        .p2fd: [
            .salim:        .tip(.produceAmrEndsAsMajzum),
            .mahmuz:       .tip(.produceAmrEndsAsMajzum),
            .mudaaf:       .tip(.produceAmrEndsAsMajzum),
            .mithalWaw:    .tip(.produceAmrEndsAsMajzum),
            .mithalYa:     .tip(.produceAmrEndsAsMajzum),
            .ajwafWaw:     .tip(.produceAmrEndsAsMajzum),
            .ajwafYa:      .tip(.produceAmrEndsAsMajzum),
            .naqisWaw:     .tip(.produceAmrEndsAsMajzum),
            .naqisYa:      .tip(.produceAmrEndsAsMajzum),
            .lafifMafruq:  .noTip,
            .lafifMaqrun:  .noTip,
        ],
        .p2fp: [
            .salim:        .tip(.produceAmrEndsAsMajzum),
            .mahmuz:       .tip(.produceAmrEndsAsMajzum),
            .mudaaf:       .tip(.produceAmrEndsAsMajzum),
            .mithalWaw:    .tip(.produceAmrEndsAsMajzum),
            .mithalYa:     .tip(.produceAmrEndsAsMajzum),
            .ajwafWaw:     .tip(.produceAmrEndsAsMajzum),
            .ajwafYa:      .tip(.produceAmrEndsAsMajzum),
            .naqisWaw:     .tip(.produceAmrEndsAsMajzum),
            .naqisYa:      .tip(.produceAmrEndsAsMajzum),
            .lafifMafruq:  .noTip,
            .lafifMaqrun:  .noTip,
        ],
    ]
}
