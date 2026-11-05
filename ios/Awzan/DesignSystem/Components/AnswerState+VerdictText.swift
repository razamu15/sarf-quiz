// How an answer's verdict word is printed: after the label before it, or on its own.

extension AnswerState {
    /// The verdict word as printed: `· missed` after a label, and `missed` on its
    /// own where nothing comes before it. Nil for a state with no word.
    ///
    ///     AnswerState.missed.verdictText(followsLabel: true)    // "· missed"
    ///     AnswerState.missed.verdictText(followsLabel: false)   // "missed"
    ///
    /// CHOICE: one function prints the word, and the chip and the option both call
    /// it, so the two can't print it two ways.
    ///
    /// Used by: ChipRole, for the word after a chip's label; AnswerOptionButton, after
    /// its English or alone; and AnswerStateVerdictTextTests.
    func verdictText(followsLabel: Bool) -> String? {
        guard let word else { return nil }
        return followsLabel ? "· \(word)" : word
    }
}
