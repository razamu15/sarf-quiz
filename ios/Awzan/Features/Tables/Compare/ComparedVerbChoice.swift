// A verb the comparison's Verb row offers, with the word its chip shows.

/// A verb the editor's Verb row offers, with the word it shows.
///
///     .lexicon(مدّ), "مَدَّ"      .wazn, "فَعَلَ"
///
/// Used by: ComparisonEditorRows.
struct ComparedVerbChoice: Hashable {
    let verb: ComparisonVerb
    /// The verb's past in the right side's form, or its first; nil when the
    /// engine has none.
    let pastWord: String?
}
