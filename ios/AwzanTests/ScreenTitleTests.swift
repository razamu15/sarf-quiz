// What a screen title draws: the English in ink, its Arabic after it in muted ink, and its line under it in muted ink.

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

    /// The line sits under the title, on its left edge, in muted ink.
    @Test func theLineSitsUnderTheTitleInMutedInk() throws {
        let drawn = try RenderedView(ScreenTitle("Practice", line: "Build a quiz.").frame(width: 360))
        let english = try #require(drawn.bounds(of: Midad.ink))
        let line = try #require(drawn.bounds(of: Midad.inkMuted))
        #expect(line.minY > english.maxY - 1, "\(english) \(line)")
        #expect(abs(line.minX - english.minX) < 3, "\(english) \(line)")
    }

    /// A control handed over sits at the trailing end of the title's row, level with it.
    @Test func aTrailingControlSitsAtTheEndOfTheRow() throws {
        let drawn = try RenderedView(
            ScreenTitle("Practice") { Rectangle().fill(Midad.select).frame(width: 44, height: 44) }.frame(width: 360))
        let english = try #require(drawn.bounds(of: Midad.ink))
        let control = try #require(drawn.bounds(of: Midad.select))
        #expect(abs(control.maxX - 360) < 1, "\(control)")
        #expect(control.minX > english.maxX, "\(english) \(control)")
        #expect(control.minY <= english.midY && english.midY <= control.maxY, "\(english) \(control)")
    }
}
