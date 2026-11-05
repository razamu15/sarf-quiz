// What the paradigm grid draws: a cell's fill, the singular column on the right, a hit outlined in select, never the sign.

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
}
