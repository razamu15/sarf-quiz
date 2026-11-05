// What a screen title draws: the English in ink, and its Arabic after it in muted ink.

import SwiftUI
import Testing
@testable import Awzan

@MainActor
struct ScreenTitleTests {
    @Test func theArabicFollowsTheTitleInMutedInk() throws {
        let drawn = try RenderedView(ScreenTitle("Sarf Quiz", arabic: "الصَّرْف").frame(width: 360))
        let english = try #require(drawn.bounds(of: Midad.ink))
        let arabic = try #require(drawn.bounds(of: Midad.inkMuted))
        #expect(arabic.minX > english.maxX, "\(english) \(arabic)")
    }

    @Test func aTitleWithoutArabicDrawsOnlyInk() throws {
        let drawn = try RenderedView(ScreenTitle("Practice").frame(width: 360))
        #expect(drawn.contains(Midad.ink))
        #expect(drawn.area(of: Midad.inkMuted) < 1)
    }

    /// It starts at the leading edge, wherever it is placed.
    @Test func theTitleStartsAtTheLeadingEdge() throws {
        let drawn = try RenderedView(ScreenTitle("Practice").frame(width: 360))
        let english = try #require(drawn.bounds(of: Midad.ink))
        #expect(english.minX < 4, "\(english)")
    }
}
