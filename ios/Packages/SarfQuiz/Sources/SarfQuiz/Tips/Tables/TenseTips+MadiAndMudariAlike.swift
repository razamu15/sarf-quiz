// The Tense grid for a word that is a māḍī and a muḍāriʿ alike, answered amr: one cell for each form.

import SarfCore

// CHOICE: keyed on the form alone. Only Form IV writes the two alike, and its tip
// names the Form IV amr, so every other form's cell is none.
extension TenseTips {
    /// A word the māḍī and the muḍāriʿ both write, with amr picked: the cell for
    /// each form. Only Form IV has such words: its majhūl māḍī of هُوَ is its
    /// manṣūb muḍāriʿ of أَنَا.
    ///
    ///     أُكْتِبَ, command picked    Form IV   tenseMadiAndMudariAlike
    ///
    /// Used by: cell(for:); TenseTipGridTests and TenseTipReport, which walk every real word.
    static let madiAndMudariAlike: [VerbForm: TipCell] = [
        .i:     .noTip,
        .ii:    .noTip,
        .iii:   .noTip,
        .iv:    .tip(.tenseMadiAndMudariAlike),
        .v:     .noTip,
        .vi:    .noTip,
        .vii:   .noTip,
        .viii:  .noTip,
        .ix:    .noTip,
        .x:     .noTip,
    ]
}
