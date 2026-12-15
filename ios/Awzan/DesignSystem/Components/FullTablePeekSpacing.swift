// How close together the table peek sets its heading, its note and its grid.

import CoreGraphics

/// The peek's two spacings. The text is the same size in both.
///
///     standard   12pt between the blocks, the grid's own rows
///     tight      8pt between them, the grid's rows closed up
///
/// Used by: FullTablePeek, which takes the first that fits.
enum FullTablePeekSpacing {
    case standard, tight

    var rowRoom: ParadigmGridRowRoom {
        switch self {
        case .standard: .standard
        case .tight:    .tight
        }
    }

    var betweenBlocks: CGFloat {
        switch self {
        case .standard: Midad.space3
        case .tight:    Midad.space2
        }
    }
}
