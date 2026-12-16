// What the floating row draws: the length capsule with tap-target segments, a gold 52pt Start to its right filling the row, and, while Start can't run, Start off and the reason on a line above the row.

import SwiftUI
import Testing
@testable import Awzan

@MainActor
struct FloatingStartRowTests {
    private func row(_ availability: StartAvailability = .ready, startLabel: String = "Start",
                     length: Int = 15, leadingButton: IconAction? = nil) throws -> RenderedView {
        try RenderedView(
            FloatingStartRow(availability: availability, leadingButton: leadingButton, lengthLabel: "How many",
                             lengths: [Segment(5, english: "5"), Segment(15, english: "15"), Segment(0, english: "∞")],
                             length: .constant(length), startLabel: startLabel) {}
                .frame(width: 390))
    }

    /// Start is a 52pt box of `action` that runs to the row's 16pt edge.
    @Test func startIsAFiftyTwoPointGoldCapsuleToTheEdge() throws {
        let drawn = try row()
        let start = try #require(drawn.bounds(of: Midad.action, tolerance: 2))
        #expect(abs(start.height - 52) < 1, "\(start)")
        #expect(abs(start.maxX - (390 - 16)) < 1.5, "\(start)")
        // It fills what the length capsule leaves.
        #expect(start.width > 150, "\(start)")
    }

    /// The chosen length is ringed in `lineStrong`, at least a tap target each way,
    /// at the row's 16pt edge and left of Start.
    @Test func theChosenLengthIsATapTargetLeftOfStart() throws {
        let drawn = try row()
        let chosen = try #require(drawn.bounds(of: Midad.lineStrong, tolerance: 2))
        let start = try #require(drawn.bounds(of: Midad.action, tolerance: 2))
        #expect(chosen.height >= Midad.tapTarget - 0.5 && chosen.width >= Midad.tapTarget - 0.5, "\(chosen)")
        #expect(chosen.maxX < start.minX, "\(chosen) \(start)")
        #expect(abs(chosen.midY - start.midY) < 1, "\(chosen) \(start)")
        // Choosing ∞ moves the ring right.
        let endless = try #require(try row(length: 0).bounds(of: Midad.lineStrong, tolerance: 2))
        #expect(endless.minX > chosen.maxX - 1, "\(chosen) \(endless)")
    }

    /// While blocked, Start loses its gold and the reason sits on a line above the row.
    @Test func whileBlockedStartIsOffAndTheReasonIsAbove() throws {
        let ready = try row()
        let blocked = try row(.blocked(reason: "Nothing — widen the selection"))
        // Start is about 52pt by 200pt.
        #expect(ready.area(of: Midad.action) - blocked.area(of: Midad.action) > 6_000)
        let reason = try #require(blocked.difference(from: row(.blocked(reason: "Nothing — widen the choice"))).bounds)
        let chosen = try #require(blocked.bounds(of: Midad.lineStrong, tolerance: 2))
        #expect(reason.maxY < chosen.minY, "\(reason) \(chosen)")
        #expect(blocked.size.height > ready.size.height + 15, "\(ready.size) \(blocked.size)")
    }

    /// Ready, nothing is drawn above the row: Start's words are its only words.
    @Test func readyTheRowIsOneLine() throws {
        let drawn = try row()
        // 52pt for the row and 12pt under it.
        #expect(abs(drawn.size.height - (52 + 12)) < 0.5, "\(drawn.size)")
        let label = try #require(drawn.difference(from: row(startLabel: "Begin")).bounds)
        let start = try #require(drawn.bounds(of: Midad.action, tolerance: 2))
        #expect(start.contains(label), "\(start) \(label)")
    }

    /// A leading button is a round button as tall as Start at the row's 16pt start, and Start still
    /// reaches the other edge.
    @Test func aLeadingButtonIsAStartHighCircleAtTheRowsStart() throws {
        let drawn = try row(leadingButton: IconAction("What this setup asks", systemImage: "questionmark.circle") {})
        // The ring of the chosen length is `lineStrong` too, so the two together.
        let rings = try #require(drawn.bounds(of: Midad.lineStrong, tolerance: 2))
        let start = try #require(drawn.bounds(of: Midad.action, tolerance: 2))
        #expect(abs(rings.minX - 16) < 1.5, "\(rings)")
        #expect(abs(rings.height - 52) < 1.5, "\(rings)")
        #expect(abs(start.maxX - (390 - 16)) < 1.5, "\(start)")
        #expect(start.width < (try #require(try row().bounds(of: Midad.action, tolerance: 2))).width - 52)
    }
}
