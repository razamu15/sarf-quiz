// One tip as the answer sheet draws it: its text, and whether the lightbulb sits beside it.

/// One tip as the sheet draws it: its text, and whether the lightbulb sits beside it.
///
/// CHOICE: it lives beside AnswerSheet, which builds it.
///
/// Used by: AnswerSheet, which builds it; AnswerSheetDetails, which draws it; and
/// AnswerSheetTests.
public struct AnswerSheetTip: Equatable, Sendable {
    public let text: String
    public let hasLightbulb: Bool
}
