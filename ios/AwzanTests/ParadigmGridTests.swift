// What the paradigm grid draws: a cell's fill, its columns, heads, rules and span, a hit outlined in select, never the sign.

import SwiftUI
import Testing
@testable import Awzan

@MainActor
struct ParadigmGridTests {
    // MARK: A cell's fill

    @Test func aHitCellIsTintedSelectSoft() {
        #expect(fill(ParadigmGridCell(pronoun: "هِيَ", word: "تَنْصُرُ", mark: .met)) == Midad.selectSoft)
    }

    @Test func aCellWithNoWordSitsOnGround() {
        #expect(fill(ParadigmGridCell(pronoun: "أَنْتُنَّ", word: nil, mark: .plain)) == Midad.ground)
    }

    @Test func anyOtherCellIsRaised() {
        #expect(fill(ParadigmGridCell(pronoun: "هُوَ", word: "يَنْصُرُ", mark: .plain)) == Midad.raised)
    }

    @Test func aHitWinsOverAGap() {
        #expect(fill(ParadigmGridCell(pronoun: "أَنْتُنَّ", word: nil, mark: .met)) == Midad.selectSoft)
    }

    /// A right pick is tinted `correctSoft` and a wrong one `wrongSoft`; a right answer left
    /// out keeps the cell's own fill, which its stripes lie over.
    @Test func aJudgedPickIsTintedByItsVerdict() {
        #expect(fill(ParadigmGridCell(pronoun: "هِيَ", word: "تَنْصُرُ", mark: .pickedRight(caption: ""))) == Midad.correctSoft)
        #expect(fill(ParadigmGridCell(pronoun: "هُوَ", word: "يَنْصُرُ", mark: .pickedWrong(caption: ""))) == Midad.wrongSoft)
        #expect(fill(ParadigmGridCell(pronoun: "أَنْتَ", word: "تَنْصُرُ", mark: .missedRight(caption: ""))) == Midad.raised)
    }

    /// Each mark has its outline colour, and an unmarked cell none.
    @Test func eachMarkHasItsOutline() {
        #expect(ParadigmGridCellMark.plain.outlineInk == nil)
        #expect(ParadigmGridCellMark.met.outlineInk == Midad.selectLine)
        #expect(ParadigmGridCellMark.pickedRight(caption: "").outlineInk == Midad.correct)
        #expect(ParadigmGridCellMark.missedRight(caption: "").outlineInk == Midad.correct)
        #expect(ParadigmGridCellMark.pickedWrong(caption: "").outlineInk == Midad.wrong)
    }

    /// A right answer left out is hatched: the grid draws `correctSoft` though no cell is filled with it.
    @Test func aMissedRightAnswerIsHatched() throws {
        let words = [("أَنْتَ", "قُلْ"), ("أَنْتُمَا", "قُولَا"), ("أَنْتُمْ", "قُولُوا"),
                     ("أَنْتِ", "قُولِي"), ("أَنْتُمَا", "قُولَا"), ("أَنْتُنَّ", "قُلْنَ")]
        func grid(_ firstMark: ParadigmGridCellMark) throws -> RenderedView {
            try rendered(.command, words.enumerated().map { place, word in
                ParadigmGridCell(pronoun: word.0, word: word.1, mark: place == 0 ? firstMark : .plain)
            })
        }
        #expect(try grid(.missedRight(caption: "also right")).points(of: Midad.correctSoft) > 50)
        #expect(!(try grid(.met)).contains(Midad.correctSoft))
    }

    /// A cell's fill with no gender shown.
    private func fill(_ cell: ParadigmGridCell) -> Color {
        ParadigmGrid.fill(of: cell, rowGender: .masculine, genderMark: .none)
    }

    // MARK: What the grid draws

    private static let heads = [
        ParadigmGridColumnHead(arabic: "مُفْرَد", english: "one"),
        ParadigmGridColumnHead(arabic: "مُثَنًّى", english: "two"),
        ParadigmGridColumnHead(arabic: "جَمْع", english: "three +"),
    ]

    /// No person labels and no gender mark, so the grid is its three columns of words.
    private static let unlabelled = ParadigmGridLabelling(personLabels: .off, language: .arabicOverEnglish, genderMark: .none)

    /// A grid with no labels, as the tests below read it.
    private func rendered(_ layout: ParadigmGridLayout, _ cells: [ParadigmGridCell],
                      heads: [ParadigmGridColumnHead]? = nil) throws -> RenderedView {
        try RenderedView(ParadigmGrid(layout, cells: cells, columnHeads: heads ?? Self.heads,
                                      rowHeads: ParadigmGridSamples.rowHeads, labelling: Self.unlabelled)
            .frame(width: 358))
    }

    /// قول, Form I, amr, from the corpus, with the cells in `hits` outlined.
    private func amr(hits: Set<String>) throws -> RenderedView {
        let words = [("أَنْتَ", "قُلْ"), ("أَنْتُمَا", "قُولَا"), ("أَنْتُمْ", "قُولُوا"),
                     ("أَنْتِ", "قُولِي"), ("أَنْتُمَا", "قُولَا"), ("أَنْتُنَّ", "قُلْنَ")]
        let cells = words.map { ParadigmGridCell(pronoun: $0.0, word: $0.1, mark: hits.contains($0.0) ? .met : .plain) }
        return try rendered(.command, cells)
    }

    /// One cell is a sixth of the grid's rows, so its tint is a fair share of the grid.
    @Test func aHitCellIsTinted() throws {
        #expect(try amr(hits: ["أَنْتَ"]).share(of: Midad.selectSoft) > 0.05)
        #expect(try amr(hits: []).share(of: Midad.selectSoft) < 0.01)
    }

    /// The outline is `selectLine`, so it shows as more of that colour than the same
    /// grid with no hit.
    @Test func aHitCellIsOutlinedInSelectLine() throws {
        let outlined = try amr(hits: ["أَنْتَ"]).share(of: Midad.selectLine)
        let plain = try amr(hits: []).share(of: Midad.selectLine)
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
        let cells = words.map { ParadigmGridCell(pronoun: $0.0, word: $0.1, mark: hits.contains($0.0) ? .met : .plain) }
        return try rendered(.fullChart, cells)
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
        let cells = (0..<6).map { _ in ParadigmGridCell(pronoun: "", word: "", mark: .plain) }
        let grid = try rendered(.command, cells, heads: heads)
        #expect(grid.share(of: Midad.ink, in: column(2, of: grid)) > 0.001)
        #expect(grid.share(of: Midad.ink, in: column(0, of: grid)) == 0)
        #expect(grid.share(of: Midad.ink, in: column(1, of: grid)) == 0)
    }

    // MARK: The outline round the hit cells

    /// نصر's māḍī with the cells at these places, in chart order, outlined: 3 is هِيَ, 6
    /// أَنْتَ, 7 the first أَنْتُمَا, 11 أَنْتُنَّ, 12 أَنَا, 13 نَحْنُ.
    private func madi(hitAt places: Set<Int>) throws -> RenderedView {
        let words = [("هُوَ", "نَصَرَ"), ("هُمَا", "نَصَرَا"), ("هُمْ", "نَصَرُوا"),
                     ("هِيَ", "نَصَرَتْ"), ("هُمَا", "نَصَرَتَا"), ("هُنَّ", "نَصَرْنَ"),
                     ("أَنْتَ", "نَصَرْتَ"), ("أَنْتُمَا", "نَصَرْتُمَا"), ("أَنْتُمْ", "نَصَرْتُمْ"),
                     ("أَنْتِ", "نَصَرْتِ"), ("أَنْتُمَا", "نَصَرْتُمَا"), ("أَنْتُنَّ", "نَصَرْتُنَّ"),
                     ("أَنَا", "نَصَرْتُ"), ("نَحْنُ", "نَصَرْنَا")]
        let cells = words.enumerated().map { place, word in
            ParadigmGridCell(pronoun: word.0, word: word.1, mark: places.contains(place) ? .met : .plain)
        }
        return try rendered(.fullChart, cells)
    }

    /// How thick each outline line is, met going down the grid at `x` or across it at `y`.
    private func weights(_ grid: RenderedView, downAt x: CGFloat) -> [CGFloat] {
        grid.runs(of: Midad.selectLine, downAt: x).map { $0.upperBound - $0.lowerBound }
    }

    private func weights(_ grid: RenderedView, acrossAt y: CGFloat) -> [CGFloat] {
        grid.runs(of: Midad.selectLine, acrossAt: y).map { $0.upperBound - $0.lowerBound }
    }

    /// One line at the outline's 2pt, give or take a blended pixel at each side. Two lines
    /// side by side are about 4.
    private func isOneLine(_ weight: CGFloat) -> Bool {
        weight > 1.3 && weight < 2.7
    }

    /// هِيَ over أَنْتَ in the singular column: three lines down it, the one between them
    /// as heavy as the other two.
    @Test func twoHitCellsOneAboveTheOtherShareOneLine() throws {
        let grid = try madi(hitAt: [3, 6])
        let lines = weights(grid, downAt: grid.size.width - 8)
        #expect(lines.count == 3)
        #expect(lines.allSatisfy(isOneLine))
    }

    /// The rule that opens أَنْتَ's person gives way to the outline on a hit cell, so the
    /// line between هِيَ and أَنْتَ has no `lineStrong` under it. The rule above أَنَا stays.
    @Test func aPersonRuleGivesWayToTheOutline() throws {
        let grid = try madi(hitAt: [3, 6])
        #expect(grid.runs(of: Midad.lineStrong, downAt: grid.size.width - 8).count == 1)
    }

    /// قول's amr with أَنْتَ and أَنْتُمَا side by side: three lines across their row.
    @Test func twoHitCellsSideBySideShareOneLine() throws {
        let grid = try amr(hits: ["أَنْتَ", "أَنْتُمَا"])
        let rowTop = try #require(grid.runs(of: Midad.selectLine, downAt: grid.size.width - 8).first)
        let lines = weights(grid, acrossAt: rowTop.upperBound + 1.5)
        #expect(lines.count == 3)
        #expect(lines.allSatisfy(isOneLine))
    }

    /// The dual column's four cells from هُمَا down to the second أَنْتُمَا, all hit: five
    /// lines down it, each one line.
    @Test func fourHitCellsInAColumnDrawFiveLines() throws {
        let grid = try madi(hitAt: [1, 4, 7, 10])
        let lines = weights(grid, downAt: grid.size.width / 3 + 8)
        #expect(lines.count == 5)
        #expect(lines.allSatisfy(isOneLine))
    }

    /// هِيَ, أَنْتَ and the أَنْتُمَا beside it make an L: every line down and across it is one.
    @Test func anLShapeOfHitCellsDrawsOneLineAtEachEdge() throws {
        let grid = try madi(hitAt: [3, 6, 7])
        let singular = weights(grid, downAt: grid.size.width - 8)
        let dual = weights(grid, downAt: grid.size.width / 3 + 8)
        #expect(singular.count == 3)
        #expect(dual.count == 2)
        let youRow = try #require(grid.runs(of: Midad.selectLine, downAt: grid.size.width / 3 + 8).first)
        let across = weights(grid, acrossAt: youRow.upperBound + 1.5)
        #expect(across.count == 3)
        #expect((singular + dual + across).allSatisfy(isOneLine))
    }

    /// نَحْنُ spans two columns: beside a hit أَنَا they share one line, and under a hit
    /// أَنْتُنَّ they share one too, while the half of نَحْنُ under the unhit أَنْتُمَا has
    /// only its own two.
    @Test func theWideCellSharesOneLineWithEachHitNeighbour() throws {
        let besideI = try madi(hitAt: [12, 13])
        let bottomRow = try #require(besideI.runs(of: Midad.selectLine, downAt: besideI.size.width - 8).first)
        let across = weights(besideI, acrossAt: bottomRow.upperBound + 1.5)
        #expect(across.count == 3)
        #expect(across.allSatisfy(isOneLine))

        let underYou = try madi(hitAt: [11, 13])
        let plural = weights(underYou, downAt: 20)
        let dual = weights(underYou, downAt: underYou.size.width / 2)
        #expect(plural.count == 3)
        #expect(dual.count == 2)
        #expect((plural + dual).allSatisfy(isOneLine))
    }

    /// A cell with no word shows a dash in the word's `ink`. Every other text here is empty,
    /// so the dashes are the only ink.
    @Test func aCellWithNoWordShowsADashInInk() throws {
        let heads = (0..<3).map { _ in ParadigmGridColumnHead(arabic: "", english: "") }
        let cells = (0..<6).map { _ in ParadigmGridCell(pronoun: "", word: nil, mark: .plain) }
        let grid = try rendered(.command, cells, heads: heads)
        #expect(grid.contains(Midad.ink))
    }
}
