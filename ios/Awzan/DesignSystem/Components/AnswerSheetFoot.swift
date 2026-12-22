// The buttons at the answer sheet's foot: the gold one, and an outlined one to its left.

/// The one or two buttons at the foot of the answer sheet.
///
///     [ Continue ][ See 3 mistakes ]     closed, with mistakes not looked at yet
///     [ Quit ][ Continue ]               open
///
/// Used by: AnswerSheet, which takes one for when it is open and one for when it is closed;
/// QuizAnswerSheetSection, which picks them; the gallery's AnswerSheetBenchSamples.
public struct AnswerSheetFoot {
    /// The outlined button, sized to its label; nil draws none.
    public let side: AnswerSheetButton?
    /// The gold button, which takes the rest of the row.
    public let main: AnswerSheetButton

    public init(side: AnswerSheetButton?, main: AnswerSheetButton) {
        self.side = side
        self.main = main
    }
}
