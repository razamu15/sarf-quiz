// The Tense grid for a word that is a māḍī and an amr alike, answered muḍāriʿ: one cell for each form.

import SarfCore

// CHOICE: keyed on the form alone. What shows the word is no muḍāriʿ is what the
// form puts in front of the root, and that holds for every verb type of the form.
extension TenseTips {
    /// A word the māḍī and the amr both write, with muḍāriʿ picked: the cell for
    /// each form. Form IX has no engine words, so its cell is none.
    ///
    ///     قُلْنَ, present picked         Form I     tenseMadiAndAmrAlike
    ///     تَعَلَّمُوا, present picked    Form V     tenseMadiAndAmrAlikeInFormVOrVI
    ///
    /// Used by: cell(for:); TenseTipGridTests and TenseTipReport, which walk every real word.
    static let madiAndAmrAlike: [VerbForm: TipCell] = [
        .i:     .tip(.tenseMadiAndAmrAlike),
        .ii:    .tip(.tenseMadiAndAmrAlike),
        .iii:   .tip(.tenseMadiAndAmrAlike),
        .iv:    .tip(.tenseMadiAndAmrAlike),
        .v:     .tip(.tenseMadiAndAmrAlikeInFormVOrVI),
        .vi:    .tip(.tenseMadiAndAmrAlikeInFormVOrVI),
        .vii:   .tip(.tenseMadiAndAmrAlike),
        .viii:  .tip(.tenseMadiAndAmrAlike),
        .ix:    .noTip,
        .x:     .tip(.tenseMadiAndAmrAlike),
    ]
}
