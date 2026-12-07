// The Tense grid for the māḍī and the amr mixed up: one cell for each form.

import SarfCore

// CHOICE: keyed on the form alone. Each tip turns on what the form puts in front of
// the root, and holds for every verb type of that form.
extension TenseTips {
    /// The māḍī and the amr mixed up, either way round: the cell for each form. Form IX has
    /// no engine words, so its cell is none.
    ///
    ///     اُكْتُبْ, past picked        Form I   tenseAmrKeepsMajzumVowels
    ///     تَعَلَّمَ, command picked    Form V   tenseFormVOrVIEnding
    ///
    /// Used by: cell(for:); TenseTipGridTests and TenseTipReport, which walk every real word.
    static let madiAndAmrMixedUp: [VerbForm: TipCell] = [
        .i:     .tip(.tenseAmrKeepsMajzumVowels),
        .ii:    .tip(.tenseAmrKeepsMajzumVowels),
        .iii:   .tip(.tenseAmrKeepsMajzumVowels),
        .iv:    .tip(.tenseAmrKeepsMajzumVowels),
        .v:     .tip(.tenseFormVOrVIEnding),
        .vi:    .tip(.tenseFormVOrVIEnding),
        .vii:   .tip(.tenseAmrKeepsMajzumVowels),
        .viii:  .tip(.tenseAmrKeepsMajzumVowels),
        .ix:    .noTip,
        .x:     .tip(.tenseAmrKeepsMajzumVowels),
    ]
}
