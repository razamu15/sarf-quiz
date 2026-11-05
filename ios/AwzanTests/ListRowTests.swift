// What a list row draws: at least 64pt high, its subtitle under the title, its Arabic after the title, and a faint chevron at its right edge.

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
        let drawn = try RenderedView(ListRow("Sound verbs", arabic: "سَالِم",
                                             subtitle: "No weak letters — the foundation.") {}.frame(width: 360))
        let chevron = try #require(drawn.bounds(of: Midad.inkFaint, tolerance: 4))
        #expect(abs(chevron.maxX - (360 - 16)) < 2, "\(chevron)")
    }

    /// The subtitle is drawn under the title in muted ink.
    @Test func theSubtitleIsDrawnUnderTheTitle() throws {
        func row(subtitle: String) throws -> RenderedView {
            try RenderedView(ListRow("Sound verbs", subtitle: subtitle) {}.frame(width: 360))
        }
        let withSubtitle = try row(subtitle: "No weak letters — the foundation.")
        let without = try row(subtitle: "")
        let words = withSubtitle.area(of: Midad.inkMuted) - without.area(of: Midad.inkMuted)
        // About 340 square points of muted words.
        #expect(words > 150, "\(words)")
        let title = try #require(withSubtitle.bounds(of: Midad.ink))
        let subtitle = try #require(withSubtitle.bounds(of: Midad.inkMuted))
        #expect(subtitle.minY > title.maxY, "\(title) \(subtitle)")
    }

    /// The Arabic adds muted ink after the title, on the title's line.
    @Test func theArabicFollowsTheTitle() throws {
        func row(_ title: String = "Sound verbs", arabic: String?) throws -> RenderedView {
            try RenderedView(ListRow(title, arabic: arabic,
                                     subtitle: "No weak letters — the foundation.") {}.frame(width: 360))
        }
        let withArabic = try row(arabic: "سَالِم")
        let without = try row(arabic: nil)
        #expect(withArabic.area(of: Midad.inkMuted) - without.area(of: Midad.inkMuted) > 20)
        // Each is found where the row changes when it alone is renamed.
        let title = try #require(withArabic.difference(from: row("Hollow verbs", arabic: "سَالِم")).bounds)
        let arabic = try #require(withArabic.difference(from: row(arabic: "مِثَال")).bounds)
        #expect(title.minX < arabic.minX, "the Arabic after the title: \(title) \(arabic)")
        #expect(arabic.minY < title.maxY && arabic.maxY > title.minY, "on one line: \(title) \(arabic)")
    }
}
