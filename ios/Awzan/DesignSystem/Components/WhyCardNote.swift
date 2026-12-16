// A short line in an Explain card's picked column, in the phrases it breaks between.

/// A line under a column's labels, or under a made-up word, held as the phrases that
/// read best kept whole. Where the line doesn't fit on one, each phrase starts its own.
///
///     a present is mabnī | only for هُنَّ and أَنْتُنَّ
///     there is no command | for هُنَّ
///     a past has no iʿrāb                       (one phrase: it wraps as it needs)
///
/// Used by: WhyCardPickedWord, which holds one; WhySideBySide, which draws it;
/// QuizCopy.whyNoWord(_:), which writes the line for each reason.
public struct WhyCardNote: Equatable, Sendable {
    /// The phrases in reading order. A phrase too wide for the box wraps inside itself.
    public let phrases: [String]

    public init(_ phrases: String...) {
        precondition(!phrases.isEmpty, "a note has at least one phrase")
        self.phrases = phrases
    }
}
