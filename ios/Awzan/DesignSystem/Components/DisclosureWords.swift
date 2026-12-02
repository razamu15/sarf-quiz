// The words a screen reader hears for a part that opens and closes in place.

/// What a screen reader says for something that opens in place: its state, open or
/// closed, and a hint for what a tap does.
///
///     DisclosureWords(expanded: "Expanded", collapsed: "Collapsed",
///                     hint: "Shows or hides each kind, and why some are not asked")
///
/// Used by: SetupBar, for its line's value and hint; DisclosureCard, for its header's;
/// PracticeWording, which words both for Practice; the gallery's PracticeHomeBench.
public struct DisclosureWords: Equatable, Sendable {
    public let expanded: String
    public let collapsed: String
    public let hint: String

    public init(expanded: String, collapsed: String, hint: String) {
        self.expanded = expanded
        self.collapsed = collapsed
        self.hint = hint
    }

    /// The state as it is read: `expanded` when open, else `collapsed`.
    ///
    /// Used by: SetupBar and DisclosureCard, for their accessibility value.
    public func state(isExpanded: Bool) -> String {
        isExpanded ? expanded : collapsed
    }
}
