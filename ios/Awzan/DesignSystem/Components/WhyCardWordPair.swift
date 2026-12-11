// The two words a Why? card sets side by side, each with the letters that differ from the other.

/// The word a wrong pick would have made and the card's own word, each with the
/// letters to colour: a letter with its ḥarakāt, counted from 0.
///
///     picked يَكْتُبُ [0, 2] · right يُكْتَبُ [0, 2]
///
/// Used by: WhySideBySide, which draws the two; WhyCard, which hands it on;
/// QuizModel.RowExplanation and WelcomeExample, which carry it.
public struct WhyCardWordPair: Equatable, Sendable {
    /// What the pick would have made: `يَكْتُبُ`.
    public let picked: String
    public let pickedLetters: Set<Int>
    /// The card's word: `يُكْتَبُ`.
    public let right: String
    public let rightLetters: Set<Int>

    public init(picked: String, pickedLetters: Set<Int>, right: String, rightLetters: Set<Int>) {
        self.picked = picked
        self.pickedLetters = pickedLetters
        self.right = right
        self.rightLetters = rightLetters
    }
}
