// The words the Stats | History page and More's row for it print.

/// The page's title and the words of More's row for it.
///
///     title                    Stats
///     moreRow(showsHistory:)   Stats and history · Your mistakes, weak spots and every past quiz
///
/// Used by: the Stats | History screen, More's Study section.
enum StatsAndHistoryCopy {
    // CHOICE: "Stats" on the page whichever segment shows, as the reviewed mockup has it:
    // the control under it names the two segments.
    static let title = "Stats"
    /// What the back chevron beside the title says to a screen reader.
    static let back = "Back"

    /// More's row for the page: its title and line, naming History only while it shows.
    ///
    ///     true    Stats and history   Your mistakes, weak spots and every past quiz
    ///     false   Stats               Your mistakes, weak spots and accuracy
    ///
    /// Used by: More's Study section.
    static func moreRow(showsHistory: Bool) -> (title: String, subtitle: String) {
        showsHistory ? ("Stats and history", "Your mistakes, weak spots and every past quiz")
            : ("Stats", "Your mistakes, weak spots and accuracy")
    }
}
