// What an Explain card's left column shows under the pick: its word, a made-up word marked as one, or a line saying why there is none.

/// What the picked column of an Explain card holds under its labels.
///
///     made(يَكْتُبُ)                                              a filled box
///     wouldBe(يُدَالَى, note: not a form we list for this verb)     a dashed, unfilled box
///     noWord(reason: there is no command for هُنَّ)                a filled box, the line alone
///
/// Used by: WhyCardWords, which holds one; WhySideBySide, which draws it.
public enum WhyCardPickedWord: Equatable, Sendable {
    /// The word the pick would have made.
    case made(WhyCardWord)
    /// A word made up to show what the pick does, with the line that says what is wrong
    /// with it. Its box is dashed and unfilled, so it doesn't pass for a real word.
    case wouldBe(WhyCardWord, note: WhyCardNote)
    /// No word, and one short line saying why.
    case noWord(reason: WhyCardNote)
}
