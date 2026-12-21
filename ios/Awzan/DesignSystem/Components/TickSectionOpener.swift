// What opens a tick section: a chevron that folds it, or a text link.

/// The control at the far end of a TickSection's heading.
///
/// Used by: TickSection and TickSectionHeading; the gallery's CoverageComponentsBench.
public enum TickSectionOpener {
    /// A chevron that shows and hides the rows. A tap on the title does the same.
    /// `words` is what a screen reader hears.
    case fold(words: DisclosureWords, toggle: () -> Void)
    /// A link: `Customize ›`. The screen decides what it opens.
    case link(label: String, action: () -> Void)
}
