// How a tick section lays out its rows: one under another, or two to a line.

/// The layout of a TickSection's rows.
///
/// Used by: TickSection; the gallery's CoverageComponentsBench.
public enum TickSectionLayout: Sendable {
    /// One row to a line, a hairline between each two.
    case list
    /// Two short rows to a line, read across: I, II, then III, IV. One to a line at the
    /// accessibility text sizes.
    case twoColumns
}
