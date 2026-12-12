// How much of an Explain card is on screen: all of it, a strip over the table, or none.

import CoreGraphics

/// The size an Explain card is drawn at, which the table opened from it decides.
///
///     full               no table, or the table on its way back down
///     strip(above: 560)  the row's name and answers, just over a table 560pt tall
///     hidden             the table needs the whole screen
///
/// Used by: WhyCard, which draws it; FullTablePeek, which says which; QuizWhySection, which
/// carries one to the other.
public enum WhyCardSize: Equatable, Sendable {
    case full
    case strip(above: CGFloat)
    case hidden
}
