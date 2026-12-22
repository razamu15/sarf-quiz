// A button the answer sheet draws: what it says, and what a tap does.

/// A button the sheet draws: what it says, and what a tap does.
///
/// CHOICE: it lives beside AnswerSheet, which takes it, so an optional button is one
/// optional value rather than a label and an action that must both be there or not.
///
/// Used by: AnswerSheet's Full table and the buttons of its AnswerSheetFoot, FootActionRow, and
/// AnswerSheetHeight's open and close, which QuizAnswerSheetSection makes.
public struct AnswerSheetButton {
    public let label: String
    public let action: () -> Void

    public init(_ label: String, action: @escaping () -> Void) {
        self.label = label
        self.action = action
    }
}
