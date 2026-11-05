// What the setup bar draws: ticked live kinds or the nothing line in `wrong`, one line per retired kind,
// and Start disabled when nothing is live.

import SwiftUI
import Testing
@testable import Awzan

@MainActor
struct SetupBarTests {
    private let voice = RetiredQuestionKind("Voice", reason: "only one voice reachable")
    private let mood = RetiredQuestionKind("Iʿrāb", reason: "iʿrāb needs the muḍāriʿ in more than one state")
    private let tense = RetiredQuestionKind("Tense", reason: "only one tense selected")

    private func bar(_ asks: SetupBarAsks, retired: [RetiredQuestionKind]) throws -> RenderedView {
        try RenderedView(
            SetupBar(heading: "This setup asks", count: "≈ 1,400", countLabel: "words",
                     asks: asks, retired: retired,
                     lengthLabel: "How many",
                     lengths: [Segment(5, english: "5"), Segment(10, english: "10")],
                     length: .constant(10),
                     startLabel: "Start") {}
                .frame(width: 390)
        )
    }

    private let live = SetupBarAsks.liveKinds(["Form", "Tense", "Who the doer is"])
    private let nothing = SetupBarAsks.nothing("Nothing — widen the selection")

    /// A live kind is ticked in `correct`; with nothing live the line is in `wrong`.
    @Test func liveKindsAreTickedAndNothingIsSaidInWrong() throws {
        let asking = try bar(live, retired: [voice])
        let empty = try bar(nothing, retired: [voice])
        #expect(asking.contains(Midad.correct, tolerance: 4))
        #expect(!empty.contains(Midad.correct, tolerance: 4))
        // A pill's ink letters on `fill` blend through a few pixels near `wrong`, so the
        // line is found by how much more of it there is.
        let wrongInk = empty.area(of: Midad.wrong, tolerance: 2) - asking.area(of: Midad.wrong, tolerance: 2)
        #expect(wrongInk > 20, "\(wrongInk)")
    }

    /// Start is a 52pt bar of `action` across the bar while something is live, and
    /// `fill` when nothing is. (Paper's `action` is also the count's ink.)
    @Test func startIsDisabledWhenNothingIsLive() throws {
        let asking = try bar(live, retired: [voice])
        let empty = try bar(nothing, retired: [voice])
        #expect(asking.area(of: Midad.action) - empty.area(of: Midad.action) > 10_000)
    }

    /// Each retired kind is one more 16pt line, 6pt under the last.
    @Test func eachRetiredKindIsOneLine() throws {
        let two = try bar(live, retired: [mood, voice])
        let three = try bar(live, retired: [tense, mood, voice])
        #expect(abs(three.size.height - two.size.height - (6 + 16)) < 0.5, "\(two.size) \(three.size)")
    }

    /// The count ends the heading's line, at the bar's right edge. With nothing live
    /// and no length chosen, the count is the only ink on the bar.
    @Test func theCountEndsTheHeadingsLine() throws {
        let drawn = try RenderedView(
            SetupBar(heading: "This setup asks", count: "Nothing", countLabel: "in scope",
                     asks: nothing, retired: [], lengthLabel: "How many",
                     lengths: [Segment(5, english: "5"), Segment(10, english: "10")], length: .constant(20),
                     startLabel: "Start") {}
                .frame(width: 390)
        )
        let count = try #require(drawn.bounds(of: Midad.ink))
        // Inside the bar's 16pt padding, on the first line.
        #expect(count.minY > 16 && count.maxY < 16 + 24, "\(count)")
        let label = try #require(drawn.bounds(of: Midad.inkMuted))
        #expect(count.maxX < label.maxX, "the muted words follow the count: \(count) \(label)")
        #expect(abs(label.maxX - (390 - 16)) < 2, "\(label)")
    }
}
