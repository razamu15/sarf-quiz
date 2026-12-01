// The words the Stats | History page and the ways in to it print.

/// The page's title and the words of its two ways in, so Home and More say the
/// same thing about it.
///
///     title            Stats and history
///     moreRowSubtitle  Your accuracy, weak spots and every past session
///
/// Used by: the Stats | History screen, Home's stat strip, More's Study section.
enum StatsAndHistoryCopy {
    static let title = "Stats and history"
    static let moreRowSubtitle = "Your accuracy, weak spots and every past session"
    /// What a screen reader says after Home's stat strip, so it is heard as a way in.
    static let stripHint = "Opens your stats and history"
}
