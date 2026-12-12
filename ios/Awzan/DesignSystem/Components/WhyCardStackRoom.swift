// Whether an Explain card's strip and the table fit on the screen together, from their measured heights.

import CoreGraphics

/// The heights of the strip and of the table at its closest, against the screen's.
///
///     iPhone 17 Pro, 778   strip 39, table 644   both fit, and the table may take 735
///     iPhone SE, 647       strip 39, table 644   the strip is left out
///
/// Used by: FullTablePeek, when it is opened from an Explain card; WhyCardStackRoomTests.
struct WhyCardStackRoom: Equatable {
    /// The screen inside its safe area.
    let screen: CGFloat
    let strip: CGFloat
    /// The whole table panel, down to its button, set as close as it goes.
    let closedUpTable: CGFloat

    /// The space between the strip and the table.
    static let gap = Midad.space1

    /// The most the table may take with the strip over it; nil when the two don't fit.
    var tableRoom: CGFloat? {
        let left = screen - strip - Self.gap
        return closedUpTable <= left ? left : nil
    }
}
