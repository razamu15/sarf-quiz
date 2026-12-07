// What a list row draws: at least 64pt high, its subtitle under the title, a faint chevron at its right edge, and for a one-line row an icon tile before the title and no line under it.

import SwiftUI
import Testing
@testable import Awzan

@MainActor
struct ListRowTests {
    @Test func aRowIsSixtyFourPointsHighWhenItsTextIsShorter() throws {
        let drawn = try RenderedView(ListRow("Default quiz length", subtitle: "10") {}.frame(width: 360))
        // Drawn sizes are thirds of a point, so they are compared to within a hair.
        #expect(abs(drawn.size.height - ListRow.minHeight) < 0.01, "\(drawn.size)")
        #expect(ListRow.minHeight == 64)
    }

    /// The chevron ends 16pt in from the right edge, in `inkFaint`.
    @Test func theChevronIsFaintAtTheRightEdge() throws {
        let drawn = try RenderedView(ListRow("Licences", subtitle: "Newsreader · Scheherazade New") {}
            .frame(width: 360))
        let chevron = try #require(drawn.bounds(of: Midad.inkFaint, tolerance: 4))
        #expect(abs(chevron.maxX - (360 - 16)) < 2, "\(chevron)")
    }

    /// The subtitle is drawn under the title in muted ink.
    @Test func theSubtitleIsDrawnUnderTheTitle() throws {
        func row(subtitle: String) throws -> RenderedView {
            try RenderedView(ListRow("Stats and history", subtitle: subtitle) {}.frame(width: 360))
        }
        let withSubtitle = try row(subtitle: "Your mistakes, weak spots and every past quiz")
        let without = try row(subtitle: "")
        let words = withSubtitle.area(of: Midad.inkMuted) - without.area(of: Midad.inkMuted)
        // About 340 square points of muted words.
        #expect(words > 150, "\(words)")
        let title = try #require(withSubtitle.bounds(of: Midad.ink))
        let subtitle = try #require(withSubtitle.bounds(of: Midad.inkMuted))
        #expect(subtitle.minY > title.maxY, "\(title) \(subtitle)")
    }

    /// A one-line row is as high as a described one: well over the 44pt a tap needs.
    @Test func aOneLineRowIsSixtyFourPointsHigh() throws {
        let drawn = try RenderedView(ListRow("Look up a verb", systemImage: "tablecells") {}.frame(width: 360))
        #expect(abs(drawn.size.height - ListRow.minHeight) < 0.01, "\(drawn.size)")
    }

    /// The icon sits on a 38pt tile in `fill`, 16pt in from the left, before the title.
    @Test func aOneLineRowHasItsIconBeforeTheTitle() throws {
        func row(_ title: String = "Look up a verb", systemImage: String = "tablecells") throws -> RenderedView {
            try RenderedView(ListRow(title, systemImage: systemImage) {}.frame(width: 360))
        }
        let drawn = try row()
        let tile = try #require(drawn.bounds(of: Midad.fill, tolerance: 2))
        #expect(abs(tile.minX - 16) < 1 && abs(tile.width - 38) < 1, "\(tile)")
        let title = try #require(drawn.difference(from: row("Look up verbs")).bounds)
        #expect(tile.maxX < title.minX, "\(tile) \(title)")
    }
}
