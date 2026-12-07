// A layout that places items left to right and wraps onto the next line when the
// line is full.
//
// An HStack can't wrap, and a grid makes every item the same width.
//
// Used by: Tables' form chips; AxisGroup, for the chips of the parse card; ChipGroup,
// for Practice's chips; DisclosureCard, for a card's answer; the prompt card's pills;
// the setup-asks block's chips; the drill card's facts; the answer sheet's fact line,
// which runs right to left.

import SwiftUI

/// Places subviews left to right, wrapping when the line is full, and left-aligned;
/// or right to left and right-aligned, when asked.
public struct FlowLayout: Layout {
    public var spacing: CGFloat
    public var lineSpacing: CGFloat
    /// Whether each line starts at the right edge and the first item sits rightmost.
    public var isRightToLeft: Bool

    public init(spacing: CGFloat = Midad.space2, lineSpacing: CGFloat = Midad.space2, isRightToLeft: Bool = false) {
        self.spacing = spacing
        self.lineSpacing = lineSpacing
        self.isRightToLeft = isRightToLeft
    }

    public func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let rows = rows(width: proposal.width ?? .infinity, subviews: subviews)
        let height = rows.reduce(0) { $0 + $1.height } + lineSpacing * CGFloat(max(0, rows.count - 1))
        let width = rows.map(\.width).max() ?? 0
        return CGSize(width: min(width, proposal.width ?? width), height: height)
    }

    public func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        var y = bounds.minY
        for row in rows(width: bounds.width, subviews: subviews) {
            var x = isRightToLeft ? bounds.maxX : bounds.minX
            for index in row.indices {
                let size = fittedSize(of: subviews[index], width: bounds.width)
                subviews[index].place(
                    at: CGPoint(x: isRightToLeft ? x - size.width : x, y: y + (row.height - size.height) / 2),
                    proposal: ProposedViewSize(size)
                )
                x += isRightToLeft ? -(size.width + spacing) : size.width + spacing
            }
            y += row.height + lineSpacing
        }
    }

    // CHOICE: an item wider than the whole line is offered the line's width, so it
    // wraps or shortens inside the line, as a pill does at the largest text sizes,
    // rather than running past the edge.
    /// An item's own size, or, when that is wider than the line, its size at the
    /// line's width.
    private func fittedSize(of subview: LayoutSubview, width limit: CGFloat) -> CGSize {
        let ideal = subview.sizeThatFits(.unspecified)
        guard ideal.width > limit else { return ideal }
        return subview.sizeThatFits(ProposedViewSize(width: limit, height: nil))
    }

    private struct Row {
        var indices: [Int] = []
        var width: CGFloat = 0
        var height: CGFloat = 0
    }

    private func rows(width limit: CGFloat, subviews: Subviews) -> [Row] {
        var rows: [Row] = []
        var row = Row()
        for index in subviews.indices {
            let size = fittedSize(of: subviews[index], width: limit)
            let needed = row.indices.isEmpty ? size.width : row.width + spacing + size.width
            // Start a new row when this item doesn't fit. An item wider than the
            // whole line still gets a row of its own.
            if needed > limit, !row.indices.isEmpty {
                rows.append(row)
                row = Row()
            }
            row.width = row.indices.isEmpty ? size.width : row.width + spacing + size.width
            row.height = max(row.height, size.height)
            row.indices.append(index)
        }
        if !row.indices.isEmpty { rows.append(row) }
        return rows
    }
}
