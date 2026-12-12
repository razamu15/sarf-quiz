// How close together the table peek sets its heading, its note and its grid.

import CoreGraphics

/// The peek's three spacings. The text is the same size in all of them.
///
///     standard         12pt between the blocks, the grid's own rows
///     tight            8pt between them, the grid's rows closed up
///     tightUnderStrip  the same rows, 4pt between the blocks and the heading up to the grab bar:
///                      24pt less, which leaves an Explain card's strip its room over a table with
///                      a note on an iPhone 17 Pro
///
/// Used by: FullTablePeek, which takes the first that fits.
enum FullTablePeekSpacing {
    case standard, tight, tightUnderStrip

    var rowRoom: ParadigmGridRowRoom {
        switch self {
        case .standard:                .standard
        case .tight, .tightUnderStrip: .tight
        }
    }

    var betweenBlocks: CGFloat {
        switch self {
        case .standard:        Midad.space3
        case .tight:           Midad.space2
        case .tightUnderStrip: Midad.space1
        }
    }

    /// How far the heading moves up, into the room the Arabic face leaves over its line.
    var headingLift: CGFloat {
        switch self {
        case .standard, .tight: 0
        case .tightUnderStrip:  Midad.space4
        }
    }
}
