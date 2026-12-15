// An action a component draws with an icon: the SF Symbol, its words, and what a tap does.

/// An action drawn with an icon. The words are shown beside the icon or only spoken,
/// as the component that draws it decides.
///
///     IconAction("Report a problem", systemImage: "exclamationmark.bubble") { report() }
///
/// CHOICE: one value, so an optional icon button is one optional argument rather than
/// an icon, words and an action that must all be there or not.
///
/// Used by: QuizBar (a faint icon after the count), AnswerSheet (an outlined button
/// after the tips), FloatingStartRow (a round button before the lengths).
public struct IconAction {
    /// What the action says: shown beside the icon, or what VoiceOver reads for it.
    public let label: String
    public let systemImage: String
    public let action: () -> Void

    public init(_ label: String, systemImage: String, action: @escaping () -> Void) {
        self.label = label
        self.systemImage = systemImage
        self.action = action
    }
}
