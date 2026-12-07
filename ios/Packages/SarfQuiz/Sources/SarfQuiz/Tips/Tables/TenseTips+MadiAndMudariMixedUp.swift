// The Tense grid for the māḍī and the muḍāriʿ mixed up: one cell for each form.

import SarfCore

// CHOICE: keyed on the form alone. Each tip turns on what the form puts in front of
// the root, and holds for every verb type of that form.
extension TenseTips {
    /// The māḍī and the muḍāriʿ mixed up, either way round: the cell for each form. Form IX has
    /// no engine words, so its cell is none.
    ///
    ///     نَصَرَ, present picked       Form I   tensePrefixInFront
    ///     يُكْتِبُ, past picked        Form IV  tenseFormIVHamza
    ///     تَعَلَّمَ, present picked    Form V   tenseFormVOrVITa
    ///
    /// Used by: cell(for:); TenseTipGridTests and TenseTipReport, which walk every real word.
    static let madiAndMudariMixedUp: [VerbForm: TipCell] = [
        .i:     .tip(.tensePrefixInFront),
        .ii:    .tip(.tensePrefixInFront),
        .iii:   .tip(.tensePrefixInFront),
        .iv:    .tip(.tenseFormIVHamza),
        .v:     .tip(.tenseFormVOrVITa),
        .vi:    .tip(.tenseFormVOrVITa),
        .vii:   .tip(.tenseHamzatAlWasl),
        .viii:  .tip(.tenseHamzatAlWasl),
        .ix:    .noTip,
        .x:     .tip(.tenseHamzatAlWasl),
    ]
}
