// What stands at the far end of a tick row: an Arabic word or a muted English one.

/// The far end of a TickRow.
///
/// Used by: TickRow; the gallery's CoverageComponentsBench.
public enum TickRowTrailing: Equatable, Sendable {
    /// The Arabic term or pattern: `سَالِم`, `فَعَّلَ`.
    case arabic(String)
    /// A muted word: `Included`.
    case note(String)
}
