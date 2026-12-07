// The Tense grid for the muḍāriʿ and the amr mixed up: one cell for each form.

import SarfCore

// CHOICE: keyed on the form alone. Each tip turns on what the form puts in front of
// the root, and holds for every verb type of that form.
extension TenseTips {
    /// The muḍāriʿ and the amr mixed up, either way round: the cell for each form. Form IX has
    /// no engine words, so its cell is none.
    ///
    ///     تَكْتُبْ, command picked     Form I   tensePrefixKeptInJazm
    ///     أَكْتِبْ, present picked     Form IV  tenseFormIVAmr
    ///     تَعَلَّمْ, present picked    Form V   tenseFormVOrVIAmr
    ///
    /// Used by: cell(for:); TenseTipGridTests and TenseTipReport, which walk every real word.
    static let mudariAndAmrMixedUp: [VerbForm: TipCell] = [
        .i:     .tip(.tensePrefixKeptInJazm),
        .ii:    .tip(.tensePrefixKeptInJazm),
        .iii:   .tip(.tensePrefixKeptInJazm),
        .iv:    .tip(.tenseFormIVAmr),
        .v:     .tip(.tenseFormVOrVIAmr),
        .vi:    .tip(.tenseFormVOrVIAmr),
        .vii:   .tip(.tensePrefixKeptInJazm),
        .viii:  .tip(.tensePrefixKeptInJazm),
        .ix:    .noTip,
        .x:     .tip(.tensePrefixKeptInJazm),
    ]
}
