// What the stat strip shows: a student's numbers, or a line saying there are none yet.

/// The stat strip's two states. With history it shows three numbers and, when one
/// question has enough answers, the weakest; before the first drill one line
/// replaces it all, so a fresh start never reads as a score of zero.
///
/// Used by: StatStrip, which draws the state its init made; StatStripTests.
enum StatStripContent: Equatable {
    /// The three numbers, and the weakest question when there is one.
    case history(streak: StatFigure, thisWeek: StatFigure, accuracy: StatFigure, weakest: WeakestQuestion?)
    /// No answers yet: `No drills yet`, and a line saying what will show up.
    case noHistory(title: String, explanation: String)
}
