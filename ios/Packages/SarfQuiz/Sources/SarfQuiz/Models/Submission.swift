// What the quiz run hands grade(): the student's picks or text, before they are judged.

// CHOICE: its own shape, apart from GivenAnswer: sets and a map by axis go in;
// lists in order and a verdict per row are kept.
/// What the student did, before it is judged. One case per response mode. It is
/// not saved; grade() turns it into an Answer.
///
///     choice   picked [word("تُنْصَرُ")]
///     typed    text "يَنْصُرُ "          as typed: not yet normalised or trimmed
///     parse    picked [doer: [p3fs], tense: [mudari], …]
///
/// grade() takes only what Check lets the screen send, and stops on anything
/// else: the question's own mode; picks it offered, for rows it asks; a pick on
/// a choice and on every row; one where one is asked; a word that isn't blank
/// once trimmed.
///
/// Used by: the quiz run (builds it from the screen's picks), grade().
public enum Submission: Hashable, Sendable {
    case choice(picked: Set<OptionKey>)
    case typed(text: String)
    case parse(picked: [ParseAxis: Set<OptionKey>])
}
