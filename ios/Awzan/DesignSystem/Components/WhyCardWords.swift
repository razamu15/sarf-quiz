// What the two columns of a Why? card hold under their labels: the pick's word or why it has none, and the card's word.

/// The words of a Why? card's two columns.
///
///     made(يَكْتُبُ [0, 2])                          يُكْتَبُ [0, 2]
///     noWord(reason: there is no command for هُنَّ)  نَوَّلْنَ []
///
/// Used by: WhySideBySide, which draws them; WhyCard, which hands them on;
/// QuizModel.RowExplanation and WelcomeExample, which carry them.
public struct WhyCardWords: Equatable, Sendable {
    public let picked: WhyCardPickedWord
    /// The card's own word.
    public let right: WhyCardWord

    public init(picked: WhyCardPickedWord, right: WhyCardWord) {
        self.picked = picked
        self.right = right
    }
}
