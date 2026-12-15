// The outline round one marked cell of the paradigm grid: on the cell's edges, so two marked cells side by side share one line.

import SwiftUI

/// The outline of one marked cell in a ParadigmGrid (a cell the word met, or a judged
/// pick), for stroking at `lineWidth`. The line runs along the cell's edges, half in the
/// cell and half in its neighbour, so where two marked cells meet their lines fall on the
/// same place and draw one line, as heavy as the outer ones.
///
///     هِيَ  hit       ┏━━━━━┓
///     أَنْتَ hit      ┣━━━━━┫     one line between them, not two
///                    ┗━━━━━┛
///
/// Along the grid's own edge the line moves inside, so none of it is cut off, and at a
/// corner of the grid it rounds with the grid.
///
/// CHOICE: two marked cells that touch keep a line between them, as heavy as the rest, so
/// each still reads as its own cell; a line round only the group would make them one.
///
/// Used by: ParadigmGrid, over each marked cell in its outline layer; ParadigmGridHitOutlineTests.
struct ParadigmGridHitOutline: Shape {
    /// Which of the cell's sides are the grid's own edge. Leading and trailing follow the
    /// layout direction, as the shape is drawn in it: right to left, leading is the right.
    let onGridEdge: (leading: Bool, trailing: Bool, bottom: Bool)
    /// The radius of the grid's own corners.
    let gridCornerRadius: CGFloat

    /// The outline's weight, at every edge.
    nonisolated static let lineWidth: CGFloat = 2

    func path(in cell: CGRect) -> Path {
        let radius = max(0, gridCornerRadius - Self.lineWidth / 2)
        let edge = onGridEdge
        return Path(roundedRect: Self.lineRect(of: cell, onGridEdge: edge),
                    cornerRadii: RectangleCornerRadii(topLeading: 0,
                                                      bottomLeading: edge.bottom && edge.leading ? radius : 0,
                                                      bottomTrailing: edge.bottom && edge.trailing ? radius : 0,
                                                      topTrailing: 0),
                    style: .continuous)
    }

    /// Where the line runs: on the cell's edges, and half the line's weight inside on the
    /// sides that are the grid's own edge.
    ///
    ///     a cell at x 240…360, y 250…300, on the grid's trailing and bottom edges
    ///         →   x 240…359, y 250…299
    ///
    /// Used by: path(in:), and ParadigmGridHitOutlineTests.
    nonisolated static func lineRect(of cell: CGRect, onGridEdge edge: (leading: Bool, trailing: Bool, bottom: Bool)) -> CGRect {
        let inset = lineWidth / 2
        let minX = edge.leading ? cell.minX + inset : cell.minX
        let maxX = edge.trailing ? cell.maxX - inset : cell.maxX
        let maxY = edge.bottom ? cell.maxY - inset : cell.maxY
        return CGRect(x: minX, y: cell.minY, width: maxX - minX, height: maxY - cell.minY)
    }
}
