// The layout of the comparison table: one set of columns shared by every row.

import SwiftUI

/// Places its cells in rows of four (decoration, pronoun, left word, right word) under one
/// set of column widths, so every row lines up. The words take the width first: the
/// pronoun column gives way down to a fifth of the table before any word is scaled.
/// Within a row the two words are shrunk by the same factor, so they stay one size, and a
/// word is never wrapped. Headings and absent-word text wrap to their column instead.
///
/// Used by: ComparisonTable; ComparisonTableTests, through the table.
struct ComparisonColumns: Layout {
    /// Cells in one row.
    private static let cellsPerRow = 4
    /// Space at both ends of a row, inside the box.
    private static let sidePadding = Midad.space3
    /// Space between the pronoun column and the words, and between the two words.
    private static let columnGap = Midad.space2
    /// Space above and below a row's tallest cell.
    private static let rowPadding = Midad.space1
    /// The smallest share of the table the pronoun column is squeezed to.
    private static let narrowestPronounShare: CGFloat = 0.2

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let plan = plan(width: proposal.width, subviews: subviews)
        return CGSize(width: plan.width, height: plan.rowHeights.reduce(0, +))
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        let plan = plan(width: bounds.width, subviews: subviews)
        let pronounX = bounds.minX + Self.sidePadding
        let leftCenterX = pronounX + plan.pronounWidth + Self.columnGap + plan.wordWidth / 2
        let rightCenterX = leftCenterX + plan.wordWidth + Self.columnGap
        var top = bounds.minY
        for row in plan.rowHeights.indices {
            let height = plan.rowHeights[row]
            let middle = top + height / 2
            let cells = subviews[row * Self.cellsPerRow..<(row + 1) * Self.cellsPerRow]
            let decor = cells[cells.startIndex], pronoun = cells[cells.startIndex + 1]
            let left = cells[cells.startIndex + 2], right = cells[cells.startIndex + 3]
            decor.place(at: CGPoint(x: bounds.minX, y: top), anchor: .topLeading,
                        proposal: ProposedViewSize(width: bounds.width, height: height))
            pronoun.place(at: CGPoint(x: pronounX, y: middle), anchor: .leading,
                          proposal: ProposedViewSize(width: plan.pronounWidth, height: nil))
            left.place(at: CGPoint(x: leftCenterX, y: middle), anchor: .center, proposal: plan.leftProposals[row])
            right.place(at: CGPoint(x: rightCenterX, y: middle), anchor: .center, proposal: plan.rightProposals[row])
            top += height
        }
    }

    // MARK: - The plan

    /// Everything both passes need: the column widths, each row's height, and what each
    /// word is offered.
    private struct Plan {
        var width: CGFloat
        var pronounWidth: CGFloat
        var wordWidth: CGFloat
        var rowHeights: [CGFloat]
        var leftProposals: [ProposedViewSize]
        var rightProposals: [ProposedViewSize]
    }

    private func plan(width proposedWidth: CGFloat?, subviews: Subviews) -> Plan {
        precondition(subviews.count % Self.cellsPerRow == 0, "ComparisonColumns takes rows of \(Self.cellsPerRow) cells")
        let rowCount = subviews.count / Self.cellsPerRow
        func cell(_ row: Int, _ slot: Int) -> LayoutSubview { subviews[row * Self.cellsPerRow + slot] }
        /// The width a cell takes at its own size; zero for a cell that is not a word.
        func wordIdeal(_ row: Int, _ slot: Int) -> CGFloat {
            cell(row, slot).comparisonCellKind == .word ? cell(row, slot).sizeThatFits(.unspecified).width : 0
        }

        let pronounIdeal = (0..<rowCount).map { cell($0, 1).sizeThatFits(.unspecified).width }.max() ?? 0
        let wordIdeals = (0..<rowCount).map { max(wordIdeal($0, 2), wordIdeal($0, 3)) }
        let widestWord = wordIdeals.max() ?? 0

        let sideSpace = 2 * Self.sidePadding + 2 * Self.columnGap
        let width = proposedWidth ?? (sideSpace + pronounIdeal + 2 * widestWord)
        let content = max(0, width - sideSpace)
        // The pronoun column keeps what it needs while the words fit; otherwise it gives up
        // the shortfall, but no more than down to its narrowest.
        let pronounWidth = min(pronounIdeal, max(content * Self.narrowestPronounShare, content - 2 * widestWord))
        let wordWidth = (content - pronounWidth) / 2

        var plan = Plan(width: width, pronounWidth: pronounWidth, wordWidth: wordWidth,
                        rowHeights: [], leftProposals: [], rightProposals: [])
        for row in 0..<rowCount {
            // One shrink factor for the row, from its wider word, applied to both.
            let scale = wordIdeals[row] > wordWidth ? wordWidth / wordIdeals[row] : 1
            let proposals = [2, 3].map { slot in
                proposal(for: cell(row, slot), ideal: wordIdeal(row, slot), scale: scale, columnWidth: wordWidth)
            }
            plan.leftProposals.append(proposals[0])
            plan.rightProposals.append(proposals[1])
            let heights = [
                cell(row, 1).sizeThatFits(ProposedViewSize(width: pronounWidth, height: nil)).height,
                cell(row, 2).sizeThatFits(proposals[0]).height,
                cell(row, 3).sizeThatFits(proposals[1]).height,
            ]
            plan.rowHeights.append((heights.max() ?? 0) + 2 * Self.rowPadding)
        }
        return plan
    }

    /// What a word-column cell is offered. A word gets its own width times the row's factor,
    /// so both words of a row scale alike; a heading or absent-word text gets the column.
    private func proposal(for cell: LayoutSubview, ideal: CGFloat, scale: CGFloat, columnWidth: CGFloat) -> ProposedViewSize {
        switch cell.comparisonCellKind {
        case .word: scale < 1 ? ProposedViewSize(width: ideal * scale, height: nil) : .unspecified
        case .heading, .absentWord: ProposedViewSize(width: columnWidth, height: nil)
        case .rowDecor, .pronoun: preconditionFailure("A \(cell.comparisonCellKind) cell cannot sit in a word column")
        }
    }
}
