// What a session row draws: 64pt high, subtitle under the title, score and chevron at the right, the quiet unreadable variant with neither, fitting a list group, and the score under the words at the largest text.

import SwiftUI
import Testing
@testable import Awzan

@MainActor
struct SessionRowTests {
    private func row(title: String = "Sound verbs", subtitle: String = "Today 21:30 · Break down the word",
                     score: String = "4 of 5", size: DynamicTypeSize = .large) throws -> RenderedView {
        try RenderedView(SessionRow(title, subtitle: subtitle, score: score) {}.frame(width: 360)
            .environment(\.dynamicTypeSize, size))
    }

    private func unreadable(size: DynamicTypeSize = .large) throws -> RenderedView {
        try RenderedView(SessionRow.unreadable("A session this version can't read", subtitle: "Sat 18:02 · kept in its place")
            .frame(width: 360).environment(\.dynamicTypeSize, size))
    }

    @Test func eachInitHoldsItsVariant() {
        let readable = SessionRow("Sound verbs", subtitle: "Today", score: "4 of 5") {}
        guard case .readable(let score, _) = readable.variant else { Issue.record("not readable"); return }
        #expect(score == "4 of 5")
        guard case .unreadable = SessionRow.unreadable("x", subtitle: "y").variant else { Issue.record("not unreadable"); return }
    }

    @Test func aRowIsAsTallAsAListRow() throws {
        #expect(abs(try row().size.height - ListRow.minHeight) < 0.01)
        #expect(abs(try unreadable().size.height - ListRow.minHeight) < 0.01)
    }

    @Test func theSubtitleIsUnderTheTitle() throws {
        let drawn = try row()
        let title = try #require(drawn.difference(from: row(title: "Custom")).bounds)
        let subtitle = try #require(drawn.difference(from: row(subtitle: "Sun · Write the word")).bounds)
        #expect(subtitle.minY > title.maxY - 2 && abs(subtitle.minX - title.minX) < 3, "\(title) \(subtitle)")
    }

    /// The chevron ends 16pt in from the right edge, with the score before it on the title's line.
    @Test func theScoreAndChevronAreAtTheRight() throws {
        let drawn = try row()
        let chevron = try #require(drawn.bounds(of: Midad.inkFaint, tolerance: 4))
        #expect(abs(chevron.maxX - (360 - 16)) < 2, "\(chevron)")
        let score = try #require(drawn.difference(from: row(score: "9 of 9")).bounds)
        let title = try #require(drawn.difference(from: row(title: "Custom")).bounds)
        #expect(score.maxX < chevron.minX && score.minX > title.maxX, "\(title) \(score) \(chevron)")
        #expect(score.minY < title.maxY && score.maxY > title.minY, "on the title's line")
    }

    /// The quiet variant has muted words only: no ink, no chevron.
    @Test func anUnreadableRowIsQuiet() throws {
        let drawn = try unreadable()
        #expect(drawn.bounds(of: Midad.inkFaint, tolerance: 4) == nil, "no chevron")
        #expect(drawn.bounds(of: Midad.ink) == nil, "no ink: title and score are muted")
        #expect(drawn.area(of: Midad.inkMuted) > 100)
    }

    @Test func insideAListGroupRowsAreParted() throws {
        let group = try RenderedView(ListGroup {
            SessionRow("Sound verbs", subtitle: "Today", score: "4 of 5") {}
            SessionRow.unreadable("A session this version can't read", subtitle: "Sat")
        }.frame(width: 360))
        // Two 64pt rows, a hairline between and the border round.
        #expect(abs(group.size.height - (2 * ListRow.minHeight + 1)) < 0.01, "\(group.size)")
    }

    @Test func atTheLargestTextTheScoreGoesUnderTheWords() throws {
        let drawn = try row(subtitle: "Today 21:30 · Break down the word", size: .accessibility5)
        let subtitle = try #require(drawn.difference(from: row(subtitle: "Today 09:05 · Break down the word", size: .accessibility5)).bounds)
        let score = try #require(drawn.difference(from: row(score: "9 of 9", size: .accessibility5)).bounds)
        #expect(score.minY > subtitle.maxY - 2, "\(subtitle) \(score)")
        for color in [Midad.ink, Midad.inkMuted, Midad.inkFaint] {
            if let bounds = drawn.bounds(of: color) {
                #expect(bounds.minX >= 0 && bounds.maxX <= 360, "\(bounds)")
            }
        }
        let quiet = try unreadable(size: .accessibility5)
        if let bounds = quiet.bounds(of: Midad.inkMuted) { #expect(bounds.maxX <= 360, "\(bounds)") }
    }
}
