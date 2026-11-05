// What the setup bar draws: ticks or the nothing line, a line per retired kind, the count's place, the small length row, and Start.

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

    /// Each retired kind is one more 16pt line of muted words, 6pt under the last.
    @Test func eachRetiredKindIsOneLine() throws {
        let none = try bar(live, retired: [])
        let one = try bar(live, retired: [voice])
        let three = try bar(live, retired: [tense, mood, voice])
        #expect(abs(one.size.height - none.size.height - (6 + 16)) < 0.5, "\(none.size) \(one.size)")
        #expect(abs(three.size.height - none.size.height - 3 * (6 + 16)) < 0.5, "\(none.size) \(three.size)")
        let words = one.area(of: Midad.inkMuted) - none.area(of: Midad.inkMuted)
        // One line of reason is about 370 square points of it.
        #expect(words > 150, "\(words)")
    }

    /// The length row is the small segmented row: the chosen length is a segment as
    /// high as a small one and as wide as its words, not stretched across the bar.
    @Test func theLengthRowIsTheSmallSize() throws {
        let drawn = try bar(live, retired: [voice])
        // The chosen segment's border is the only `lineStrong` on the bar.
        let chosen = try #require(drawn.bounds(of: Midad.lineStrong, tolerance: 2))
        #expect(abs(chosen.height - SegmentedRowSize.small.segmentHeight) < 0.5, "\(chosen)")
        #expect(chosen.width < 60, "\(chosen)")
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
