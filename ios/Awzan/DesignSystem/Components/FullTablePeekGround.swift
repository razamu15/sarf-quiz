// What the table peek rises over: a whole screen it dims, or an Explain card that has dimmed it already.

/// What is behind the peek as it rises.
///
/// Used by: FullTablePeek.
public enum FullTablePeekGround {
    /// The quiz, Results or a saved question, which the peek dims.
    case screen
    /// An Explain card over the dimmed quiz. The peek dims nothing more, says the answer in
    /// one line over its heading, and hides the card while it is up.
    ///
    /// - `answerLine`: what the row is and what was picked: `It is هُمَا (f) or أَنْتُمَا (m, f). You picked هُمَا (f) ✓ and هُوَ ✕.`
    /// - `hideCard`: hides the card as the panel rises, and shows it again as the panel goes.
    case whyCard(answerLine: String, hideCard: (Bool) -> Void)
}
