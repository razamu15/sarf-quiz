// What a topic card can be tapped for: a tick that picks it, or a button that adds it.

/// The one control on a TopicCard. A card with none is only read.
///
/// Used by: TopicCard; the gallery's CoverageComponentsBench.
public enum TopicCardAccessory {
    /// A tick box before the name. The whole card takes the tap, and is tinted while ticked.
    case tick(isTicked: Bool, toggle: () -> Void)
    /// A small button at the far end: `Add`.
    case add(label: String, action: () -> Void)
}
