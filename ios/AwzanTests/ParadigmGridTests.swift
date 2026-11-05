// What the paradigm grid draws: a cell's fill, its columns, heads, rules and span, a hit outlined in select, never the sign.

import SwiftUI
import Testing
@testable import Awzan

@MainActor
struct ParadigmGridTests {
    // MARK: A cell's fill

    @Test func aHitCellIsTintedSelectSoft() {
        #expect(ParadigmGrid.fill(of: ParadigmGridCell(pronoun: "هِيَ", word: "تَنْصُرُ", isHit: true)) == Midad.selectSoft)
    }

    @Test func aCellWithNoWordSitsOnGround() {
        #expect(ParadigmGrid.fill(of: ParadigmGridCell(pronoun: "أَنْتُنَّ", word: nil, isHit: false)) == Midad.ground)
    }

    @Test func anyOtherCellIsRaised() {
        #expect(ParadigmGrid.fill(of: ParadigmGridCell(pronoun: "هُوَ", word: "يَنْصُرُ", isHit: false)) == Midad.raised)
    }

    @Test func aHitWinsOverAGap() {
        #expect(ParadigmGrid.fill(of: ParadigmGridCell(pronoun: "أَنْتُنَّ", word: nil, isHit: true)) == Midad.selectSoft)
    }

    // MARK: What the grid draws

    private static let heads = [
        ParadigmGridColumnHead(arabic: "مُفْرَد", english: "one"),
        ParadigmGridColumnHead(arabic: "مُثَنًّى", english: "two"),
        ParadigmGridColumnHead(arabic: "جَمْع", english: "three +"),
    ]

    /// قول, Form I, amr, from the corpus, with the cells in `hits` outlined.
    private func amr(hits: Set<String>) throws -> RenderedView {
        let words = [("أَنْتَ", "قُلْ"), ("أَنْتُمَا", "قُولَا"), ("أَنْتُمْ", "قُولُوا"),
                     ("أَنْتِ", "قُولِي"), ("أَنْتُمَا", "قُولَا"), ("أَنْتُنَّ", "قُلْنَ")]
        let cells = words.map { ParadigmGridCell(pronoun: $0.0, word: $0.1, isHit: hits.contains($0.0)) }
        return try RenderedView(ParadigmGrid(.command, cells: cells, columnHeads: Self.heads).frame(width: 358))
    }

    /// One cell is a sixth of the grid's rows, so its tint is a fair share of the grid.
    @Test func aHitCellIsTinted() throws {
        #expect(try amr(hits: ["أَنْتَ"]).share(of: Midad.selectSoft) > 0.05)
        #expect(try amr(hits: []).share(of: Midad.selectSoft) < 0.01)
    }

    /// The outline is `select`, which in Paper is the ink of the letters, so it shows as
    /// more of that colour than the same grid with no hit.
    @Test func aHitCellIsOutlinedInSelect() throws {
        let outlined = try amr(hits: ["أَنْتَ"]).share(of: Midad.select)
        let plain = try amr(hits: []).share(of: Midad.select)
        #expect(outlined > plain + 0.005)
    }

    /// The columns read right to left: أَنْتَ, the first cell, is in the singular column,
    /// on the grid's right, so its tint is there and not on the left.
    @Test func theSingularColumnIsOnTheRight() throws {
        let grid = try amr(hits: ["أَنْتَ"])
        let third = CGSize(width: grid.size.width / 3, height: grid.size.height)
        let rightColumn = CGRect(origin: CGPoint(x: third.width * 2, y: 0), size: third)
        let leftColumn = CGRect(origin: .zero, size: third)
        #expect(grid.share(of: Midad.selectSoft, in: rightColumn) > 0.1)
        #expect(grid.share(of: Midad.selectSoft, in: leftColumn) < 0.01)
    }

    /// The hit is a container's look, so it is never the sign, which belongs to letters.
    @Test func aHitIsNeverRed() throws {
        #expect(try !amr(hits: ["أَنْتَ", "أَنْتِ"]).contains(Midad.sign))
    }

    // MARK: What the grid draws from its layout

    /// نصر, Form I, māḍī, maʿrūf, from the corpus, with the cells in `hits` outlined.
    private func madi(hits: Set<String>) throws -> RenderedView {
        let words = [("هُوَ", "نَصَرَ"), ("هُمَا", "نَصَرَا"), ("هُمْ", "نَصَرُوا"),
                     ("هِيَ", "نَصَرَتْ"), ("هُمَا", "نَصَرَتَا"), ("هُنَّ", "نَصَرْنَ"),
                     ("أَنْتَ", "نَصَرْتَ"), ("أَنْتُمَا", "نَصَرْتُمَا"), ("أَنْتُمْ", "نَصَرْتُمْ"),
                     ("أَنْتِ", "نَصَرْتِ"), ("أَنْتُمَا", "نَصَرْتُمَا"), ("أَنْتُنَّ", "نَصَرْتُنَّ"),
                     ("أَنَا", "نَصَرْتُ"), ("نَحْنُ", "نَصَرْنَا")]
        let cells = words.map { ParadigmGridCell(pronoun: $0.0, word: $0.1, isHit: hits.contains($0.0)) }
        return try RenderedView(ParadigmGrid(.fullChart, cells: cells, columnHeads: Self.heads).frame(width: 358))
    }

    /// One of the grid's three columns, the whole grid's height: 0 is the left one.
    private func column(_ index: Int, of grid: RenderedView) -> CGRect {
        let width = grid.size.width / 3
        return CGRect(x: width * CGFloat(index), y: 0, width: width, height: grid.size.height)
    }

    /// The rows of points, top to bottom, where most of the grid's width is the colour:
    /// the rules between rows.
    ///
    /// CHOICE: a rule is found as a row or column of points that is mostly its colour, here
    /// and in `ruledColumns`, so a test sees a 1.5pt rule without working out where the
    /// grid's rows and columns fall.
    private func ruledRows(in grid: RenderedView, _ color: Color) -> [CGFloat] {
        stride(from: 0, to: grid.size.height.rounded(.down), by: 1).filter { y in
            grid.share(of: color, in: CGRect(x: 0, y: y, width: grid.size.width, height: 1)) > 0.5
        }
    }

    /// The columns of points, left to right, where most of the grid's height is the colour,
    /// leaving out the grid's own border: the rules between columns.
    private func ruledColumns(in grid: RenderedView, _ color: Color) -> [CGFloat] {
        stride(from: 2, to: grid.size.width.rounded(.down) - 2, by: 1).filter { x in
            grid.share(of: color, in: CGRect(x: x, y: 0, width: 1, height: grid.size.height)) > 0.5
        }
    }

    /// نَحْنُ spans the dual and plural columns, so its tint reaches the left column; أَنَا
    /// keeps the right one.
    @Test func weSpansTheTwoLeftColumns() throws {
        let grid = try madi(hits: ["نَحْنُ"])
        #expect(grid.share(of: Midad.selectSoft, in: column(0, of: grid)) > 0.08)
        #expect(grid.share(of: Midad.selectSoft, in: column(1, of: grid)) > 0.08)
        #expect(grid.share(of: Midad.selectSoft, in: column(2, of: grid)) < 0.01)
    }

    /// A 1.5pt `lineStrong` rule runs the grid's width where the person changes: above
    /// أَنْتَ and above أَنَا. The command is one person, so it has none.
    @Test func aRuleInLineStrongOpensEachPerson() throws {
        let fullChart = try ruledRows(in: madi(hits: []), Midad.lineStrong)
        let command = try ruledRows(in: amr(hits: []), Midad.lineStrong)
        try #require(fullChart.count >= 2)
        // Two rules, two rows of cells apart, not one thick one.
        #expect(fullChart.last! - fullChart.first! > 100)
        #expect(command.isEmpty)
    }

    /// A `line` hairline runs down between the columns, two of them, and none at the grid's
    /// left edge but its border.
    @Test func aHairlineRunsBetweenTheColumns() throws {
        let grid = try amr(hits: [])
        let rules = ruledColumns(in: grid, Midad.line)
        let third = grid.size.width / 3
        #expect(rules.contains { abs($0 - third) <= 1.5 })
        #expect(rules.contains { abs($0 - third * 2) <= 1.5 })
    }

    /// The heads come right to left like the cells: مُفْرَد, the first, sits over the right
    /// column. Only the first head has text here, so its ink shows which column it is over.
    ///
    /// CHOICE: a test reads one part of a drawing by leaving every other text empty, as
    /// here, or by comparing two drawings that differ only in that part, since a test cannot
    /// read what SwiftUI drew as a tree of views.
    @Test func theFirstHeadIsOverTheRightColumn() throws {
        let heads = [
            ParadigmGridColumnHead(arabic: "مُفْرَد", english: "one"),
            ParadigmGridColumnHead(arabic: "", english: ""),
            ParadigmGridColumnHead(arabic: "", english: ""),
        ]
        let cells = (0..<6).map { _ in ParadigmGridCell(pronoun: "", word: "", isHit: false) }
        let grid = try RenderedView(ParadigmGrid(.command, cells: cells, columnHeads: heads).frame(width: 358))
        #expect(grid.share(of: Midad.ink, in: column(2, of: grid)) > 0.001)
        #expect(grid.share(of: Midad.ink, in: column(0, of: grid)) == 0)
        #expect(grid.share(of: Midad.ink, in: column(1, of: grid)) == 0)
    }

    /// A cell with no word shows a dash in the word's `ink`. Every other text here is empty,
    /// so the dashes are the only ink.
    @Test func aCellWithNoWordShowsADashInInk() throws {
        let heads = (0..<3).map { _ in ParadigmGridColumnHead(arabic: "", english: "") }
        let cells = (0..<6).map { _ in ParadigmGridCell(pronoun: "", word: nil, isHit: false) }
        let grid = try RenderedView(ParadigmGrid(.command, cells: cells, columnHeads: heads).frame(width: 358))
        #expect(grid.contains(Midad.ink))
    }
}
