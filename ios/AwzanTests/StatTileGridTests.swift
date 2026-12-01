// What the stat tile grid draws: two columns, an odd tile alone on the left, an absent value in faint ink, a second caption, equal heights in a row, and one column at the largest text.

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
        var figures = ["41", "2,341", "78%", "6 days"]
        let drawn = try grid(tiles(figures), size: size)
        figures[index] = "9"
        return try #require(drawn.difference(from: grid(tiles(figures), size: size)).bounds, "no figure \(index)")
    }

    @Test func oneColumnOnlyAtTheAccessibilitySizes() {
        #expect(StatTileGrid.columnCount(at: .large) == 2)
        #expect(StatTileGrid.columnCount(at: .xxxLarge) == 2)
        #expect(StatTileGrid.columnCount(at: .accessibility1) == 1)
        #expect(StatTileGrid.columnCount(at: .accessibility5) == 1)
    }

    /// Two 176pt columns 8pt apart; a figure sits 12pt inside its tile.
    @Test func tilesFillTwoColumnsLeftToRight() throws {
        let first = try figure(0), second = try figure(1), third = try figure(2), fourth = try figure(3)
        #expect(abs(first.minX - 12) < 3 && abs(third.minX - 12) < 3, "\(first) \(third)")
        #expect(abs(second.minX - (184 + 12)) < 3 && abs(fourth.minX - (184 + 12)) < 3, "\(second) \(fourth)")
        #expect(third.minY > first.maxY && fourth.minY > second.maxY, "the second row under the first")
    }

    @Test func anOddLastTileSitsAloneInTheLeftColumn() throws {
        func drawn(_ last: String) throws -> RenderedView { try grid(tiles(["41", "2,341", last])) }
        let alone = try #require(drawn("78%").difference(from: drawn("9")).bounds)
        #expect(abs(alone.minX - 12) < 3, "\(alone)")
        // Its card is a column wide, not the grid's width: the right half of the last row is empty.
        let height = try drawn("78%").size.height
        let emptyRight = try drawn("78%").share(of: Midad.raised, in: CGRect(x: 190, y: height - 40, width: 160, height: 30))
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
        let drawn = try grid(tiles(["41", "2,341", "78%", "6 days"], detail: "best 14"))
        let bottom = CGRect(x: 200, y: 0, width: 140, height: 1)
        // The first row has no detail; the second row's left tile is the shorter of its pair.
        let lastRow = bottom.offsetBy(dx: -184, dy: drawn.size.height - 1)
        #expect(drawn.share(of: Midad.line, in: lastRow) > 0.8, "the left card's bottom border")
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
