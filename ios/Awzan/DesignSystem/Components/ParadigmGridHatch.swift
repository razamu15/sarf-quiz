// The diagonal stripes over a grid cell that is a right answer left out.

import SwiftUI

/// Thin stripes running down to the left across the whole rect, 2pt wide every 8pt,
/// for filling in `correctSoft` over a cell's own fill.
///
///     ╲ ╲ ╲ ╲
///      ╲ ╲ ╲ ╲
///
/// Used by: ParadigmGrid, over a cell marked `missedRight`.
struct ParadigmGridHatch: Shape {
    /// From the start of one stripe to the next, and a stripe's width, across the rect.
    nonisolated static let period: CGFloat = 8
    nonisolated static let stripeWidth: CGFloat = 2

    func path(in rect: CGRect) -> Path {
        var path = Path()
        // Each stripe is a band from the top edge down to the left; enough of them start
        // past the right edge to cover the bottom right corner.
        var start = rect.minX - rect.height
        while start < rect.maxX {
            path.move(to: CGPoint(x: start + rect.height, y: rect.minY))
            path.addLine(to: CGPoint(x: start + rect.height + Self.stripeWidth, y: rect.minY))
            path.addLine(to: CGPoint(x: start + Self.stripeWidth, y: rect.maxY))
            path.addLine(to: CGPoint(x: start, y: rect.maxY))
            path.closeSubpath()
            start += Self.period
        }
        return path.intersection(Path(rect))
    }
}
