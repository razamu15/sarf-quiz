// What the stat tile grid draws: three columns, a short last row keeping their widths, an absent value in faint ink, a second caption, equal heights in a row, and one column at the largest text.

import SwiftUI
import Testing
@testable import Awzan

@MainActor
struct StatTileGridTests {
    private func tiles(_ figures: [String] = ["41", "2,341", "78%", "6 days"], detail: String? = nil) -> [StatTile] {
        figures.enumerated().map { StatTile($1, caption: "caption \($0)", detail: $0 == 3 ? detail : nil) }
    }

    private func grid(_ tiles: [StatTile], size: DynamicTypeSize = .large) throws -> RenderedView {
        try RenderedView(StatTileGrid(tiles).frame(width: 360).environment(\.dynamicTypeSize, size))
    }

    /// Where tile `index`'s figure is drawn: found where the grid changes when only it does.
    private func figure(_ index: Int, size: DynamicTypeSize = .large) throws -> CGRect {
        var figures = ["41", "2,341", "78%", "64"]
        let drawn = try grid(tiles(figures), size: size)
        figures[index] = "9"
        return try #require(drawn.difference(from: grid(tiles(figures), size: size)).bounds, "no figure \(index)")
    }

    @Test func oneColumnOnlyAtTheAccessibilitySizes() {
        #expect(StatTileGrid.columnCount(at: .large) == 3)
        #expect(StatTileGrid.columnCount(at: .xxxLarge) == 3)
        #expect(StatTileGrid.columnCount(at: .accessibility1) == 1)
        #expect(StatTileGrid.columnCount(at: .accessibility5) == 1)
    }

    /// Three columns of about 115pt, 8pt apart; a figure sits 12pt inside its tile.
    @Test func tilesFillThreeColumnsLeftToRight() throws {
        let first = try figure(0), second = try figure(1), third = try figure(2), fourth = try figure(3)
        let column = (360.0 - 16) / 3 + 8
        #expect(abs(first.minX - 12) < 3 && abs(fourth.minX - 12) < 3, "\(first) \(fourth)")
        #expect(abs(second.minX - (column + 12)) < 3, "\(second)")
        #expect(abs(third.minX - (2 * column + 12)) < 3, "\(third)")
        #expect(fourth.minY > first.maxY && abs(third.minY - first.minY) < 3, "the fourth under the first row")
    }

    @Test func aShortLastRowKeepsTheColumnWidths() throws {
        func drawn(_ last: String) throws -> RenderedView { try grid(tiles(["41", "2,341", "78%", last])) }
        let alone = try #require(drawn("78%").difference(from: drawn("9")).bounds)
        #expect(abs(alone.minX - 12) < 3, "\(alone)")
        // Its card is a column wide, not the grid's width: the right two thirds of the last row are empty.
        let height = try drawn("78%").size.height
        let emptyRight = try drawn("78%").share(of: Midad.raised, in: CGRect(x: 130, y: height - 40, width: 220, height: 30))
        #expect(emptyRight < 0.05, "\(emptyRight)")
    }

    /// An absent value is the words the screen passed, in `inkFaint`; a value is in `ink`.
    @Test func anAbsentValueIsDrawnInFaintInk() throws {
        func drawn(_ tile: StatTile) throws -> RenderedView { try RenderedView(StatTileGrid([tile, tile]).frame(width: 360)) }
        let absent = try drawn(.absent("—", caption: "accuracy"))
        let present = try drawn(StatTile("—", caption: "accuracy"))
        #expect(absent.area(of: Midad.inkFaint) > 20, "\(absent.area(of: Midad.inkFaint))")
        #expect(present.area(of: Midad.inkFaint) < 5)
        #expect(present.area(of: Midad.ink) > absent.area(of: Midad.ink) + 20)
    }

    @Test func aDetailAddsALineUnderTheCaption() throws {
        func drawn(detail: String?, caption: String = "caption 3") throws -> RenderedView {
            try RenderedView(StatTileGrid([StatTile("6 days", caption: caption, detail: detail)]).frame(width: 360))
        }
        let with = try drawn(detail: "best 14"), without = try drawn(detail: nil)
        #expect(with.size.height - without.size.height > 10, "\(with.size) \(without.size)")
        let detail = try #require(with.difference(from: drawn(detail: "zest 14")).bounds)
        let caption = try #require(with.difference(from: drawn(detail: "best 14", caption: "other")).bounds)
        #expect(detail.minY > caption.minY && abs(detail.minX - caption.minX) < 3, "\(caption) \(detail)")
    }

    /// A tile whose neighbour is taller stretches to it, so the row's cards end together.
    @Test func tilesInARowAreAsTallAsTheTallest() throws {
        let drawn = try grid([StatTile("41", caption: "quizzes"), StatTile("2,341", caption: "questions"),
                              StatTile("78%", caption: "accuracy", detail: "best 14")])
        // Only the right tile has a detail; the left one's bottom border is level with it.
        let leftBottom = CGRect(x: 16, y: drawn.size.height - 1, width: 80, height: 1)
        #expect(drawn.share(of: Midad.line, in: leftBottom) > 0.8, "the left card's bottom border")
    }

    /// At the largest size each tile has the full width and its figure still fits.
    @Test func atTheLargestTextEachTileIsAColumnAndNothingClips() throws {
        let first = try figure(0, size: .accessibility5), second = try figure(1, size: .accessibility5)
        let fourth = try figure(3, size: .accessibility5)
        #expect(abs(first.minX - second.minX) < 3, "one column: \(first) \(second)")
        #expect(second.minY > first.maxY)
        #expect(fourth.maxX <= 360 - 12 + 2, "\(fourth)")
        let drawn = try grid(tiles(["41", "2,341", "78%", "6 days"], detail: "best 14"), size: .accessibility5)
        let ink = try #require(drawn.bounds(of: Midad.ink))
        #expect(ink.minX >= 0 && ink.maxX <= 360, "\(ink)")
    }
}
