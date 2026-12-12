// One answer in an Explain card's strip: its label, and whether it was right, left out or wrong.

/// An answer as the strip of an Explain card names it, with the mark before it.
///
///     ✓ she هِيَ      ＋ you (m) أَنْتَ      ✕ he هُوَ
///
/// Used by: WhyCardContents.stripAnswers, which makes them; WhyCardStrip, which draws them.
public struct WhyCardStripAnswer: Equatable, Sendable {
    /// What the mark says of the answer.
    public enum Mark: Sendable {
        /// ✓, a right answer.
        case right
        /// ＋, a right answer left out of a row with nothing picked wrong.
        case missed
        /// ✕, a wrong pick.
        case wrong
    }

    public let mark: Mark
    /// The chip's name, then the pronoun or the chip's Arabic.
    public let label: ChipLabel

    public init(mark: Mark, label: ChipLabel) {
        self.mark = mark
        self.label = label
    }
}
