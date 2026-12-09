// The word a screen uses for the doer's row: Pronoun or Subject.

/// The word the app puts on the doer's row, wherever that row is named.
///
///     pronoun   Pronoun
///     subject   Subject
///
/// A display word only: it is never saved with an answer or a session, so a saved
/// quiz shows whichever word is current. The raw values are saved in the app's settings.
///
/// Used by: the glossary's row labels (ParseAxis.label, JudgementCategory.label and
/// shortLabel) and DoerRowName.word; the app's setting; each screen and model that
/// draws a row name.
public enum DoerRowName: String, CaseIterable, Codable, Sendable {
    case pronoun
    case subject
}
