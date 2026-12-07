// What the comparison's editor offers for each axis of the right chart.

import SarfCore

/// The editor's rows, each a list of chips. A row the right chart has no use for
/// is nil and not drawn: Voice for the command, Iʿrāb outside the present. A row
/// still shows while the delta sets it, so it can be put back to "Same".
///
///     Verb     Same  فَعَلَ  Another verb…
///     Form     Same  II  III  IV  VI  VIII  X
///     Tense    Same  muḍāriʿ  amr
///     Voice    Same  majhūl
///
/// Used by: TablesModel.comparisonEditorRows, and the comparison's editor.
struct ComparisonEditorRows: Equatable {
    /// Same, the pattern, and the other verb when one is chosen.
    let verbs: [ComparisonAxisChoice<ComparedVerbChoice>]
    /// The forms the right verb has, other than the left's.
    let forms: [ComparisonAxisChoice<TablesModel.FormOption>]
    let tenses: [ComparisonAxisChoice<Tense>]
    let voices: [ComparisonAxisChoice<Voice>]?
    let moods: [ComparisonAxisChoice<Mood>]?
}
