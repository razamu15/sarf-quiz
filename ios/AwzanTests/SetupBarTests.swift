// What the setup bar draws: a tick per live kind or the nothing line, a semibold label and a lighter reason per retired kind, the count's place, the small length row, Start, and their order.

import SwiftUI
import Testing
@testable import Awzan

@MainActor
struct SetupBarTests {
    private static let voice = RetiredQuestionKind("Voice", reason: "only one voice reachable")
    private static let mood = RetiredQuestionKind("Iʿrāb", reason: "iʿrāb needs the muḍāriʿ in more than one state")
    private static let tense = RetiredQuestionKind("Tense", reason: "only one tense selected")
    private static let live = SetupBarAsks.liveKinds(["Form", "Tense", "Who the doer is"])
    private static let nothing = SetupBarAsks.nothing("Nothing — widen the selection")

    private func bar(
        heading: String = "This setup asks",
        count: String = "≈ 1,400",
        countLabel: String = "words",
        asks: SetupBarAsks = SetupBarTests.live,
        retired: [RetiredQuestionKind] = [SetupBarTests.voice],
        lengthLabel: String = "How many",
        length: Int = 10,
        startLabel: String = "Start"
    ) throws -> RenderedView {
        try RenderedView(
            SetupBar(heading: heading, count: count, countLabel: countLabel,
                     asks: asks, retired: retired,
                     lengthLabel: lengthLabel,
                     lengths: [Segment(5, english: "5"), Segment(10, english: "10")],
                     length: .constant(length),
                     startLabel: startLabel) {}
                .frame(width: 390)
        )
    }

    /// Each live kind has its own tick in `correct`; with nothing live there is no tick,
    /// and the line is in `wrong`.
    @Test func eachLiveKindIsTickedAndNothingIsSaidInWrong() throws {
        let oneKind = try bar(asks: .liveKinds(["Form"]))
        let threeKinds = try bar(asks: Self.live)
        let empty = try bar(asks: Self.nothing)
        let tick = oneKind.area(of: Midad.correct, tolerance: 4)
        // One tick is about 20 square points of it.
        #expect(tick > 10, "\(tick)")
        #expect(abs(threeKinds.area(of: Midad.correct, tolerance: 4) - 3 * tick) < tick / 2,
                "\(tick) \(threeKinds.area(of: Midad.correct, tolerance: 4))")
        #expect(!empty.contains(Midad.correct, tolerance: 4))
        // A pill's ink letters on `fill` blend through a few pixels near `wrong`, so the
        // line is found by how much more of it there is.
        let wrongInk = empty.area(of: Midad.wrong, tolerance: 2) - threeKinds.area(of: Midad.wrong, tolerance: 2)
        #expect(wrongInk > 20, "\(wrongInk)")
    }

    /// Each live kind's words are drawn, left to right in the order given.
    @Test func everyLiveKindIsDrawnInTheOrderGiven() throws {
        let drawn = try bar()
        let renamed = [["Forms", "Tense", "Who the doer is"], ["Form", "Tenses", "Who the doer is"],
                       ["Form", "Tense", "Who the doer was"]]
        let kinds = try renamed.map { labels in
            try #require(drawn.difference(from: bar(asks: .liveKinds(labels))).bounds, "\(labels)")
        }
        #expect(kinds[0].minX < kinds[1].minX && kinds[1].minX < kinds[2].minX, "\(kinds)")
    }

    /// Start is a 52pt bar of `action` across the bar while something is live, and
    /// `fill` when nothing is. (Paper's `action` is also the count's ink.)
    @Test func startIsDisabledWhenNothingIsLive() throws {
        let asking = try bar(asks: Self.live)
        let empty = try bar(asks: Self.nothing)
        #expect(asking.area(of: Midad.action) - empty.area(of: Midad.action) > 10_000)
    }

    /// Each retired kind is one more 16pt line of muted words, 6pt under the last.
    @Test func eachRetiredKindIsOneLine() throws {
        let none = try bar(retired: [])
        let one = try bar(retired: [Self.voice])
        let three = try bar(retired: [Self.tense, Self.mood, Self.voice])
        #expect(abs(one.size.height - none.size.height - (6 + 16)) < 0.5, "\(none.size) \(one.size)")
        #expect(abs(three.size.height - none.size.height - 3 * (6 + 16)) < 0.5, "\(none.size) \(three.size)")
        let words = one.area(of: Midad.inkMuted) - none.area(of: Midad.inkMuted)
        // One line of reason is about 370 square points of it.
        #expect(words > 150, "\(words)")
    }

    /// A retired kind's line is its label, at the bar's 16pt edge, then its reason; the
    /// lines run in the order given.
    @Test func eachRetiredKindPrintsItsLabelThenItsReason() throws {
        let drawn = try bar(retired: [Self.voice])
        let labelInk = drawn.area(of: Midad.inkMuted)
            - (try bar(retired: [RetiredQuestionKind("", reason: Self.voice.reason)])).area(of: Midad.inkMuted)
        // `Voice` in semibold is about 80 square points of muted ink.
        #expect(labelInk > 40, "\(labelInk)")
        let label = try #require(drawn.difference(from: bar(retired: [
            RetiredQuestionKind("Mood", reason: Self.voice.reason)])).bounds)
        let reason = try #require(drawn.difference(from: bar(retired: [
            RetiredQuestionKind("Voice", reason: "just one voice reachable")])).bounds)
        #expect(abs(label.minX - 16) < 2, "\(label)")
        #expect(reason.minX > label.minX + 20, "the reason after the label: \(label) \(reason)")

        let three = try bar(retired: [Self.tense, Self.mood, Self.voice])
        let lines = try (0..<3).map { index in
            var renamed = [Self.tense, Self.mood, Self.voice]
            renamed[index] = RetiredQuestionKind("Mood", reason: renamed[index].reason)
            return try #require(three.difference(from: bar(retired: renamed)).bounds, "\(index)")
        }
        #expect(lines[0].maxY < lines[1].minY && lines[1].maxY < lines[2].minY, "\(lines)")
    }

    /// A retired kind's label is semibold and its reason is not. The label's ink is the
    /// same word's drawn here in semibold, and the reason's is the same words' drawn in
    /// the caption's own weight, each within half the gap between the two weights.
    ///
    /// CHOICE: a weight is judged against the same words drawn here at each weight, not
    /// against a fixed amount of ink, which a change of font would move. Within half the
    /// gap, not only nearer, so a third weight (a bold label) fails too.
    @Test func aRetiredKindsLabelIsSemiboldAndItsReasonIsNot() throws {
        // With no reason, only the label differs, and where the dash after it sits.
        let labelInk = try bar(retired: [RetiredQuestionKind("Voice", reason: "")]).area(of: Midad.inkMuted)
            - bar(retired: [RetiredQuestionKind("", reason: "")]).area(of: Midad.inkMuted)
        // With the label kept, only the reason differs.
        let reasonInk = try bar(retired: [Self.voice]).area(of: Midad.inkMuted)
            - bar(retired: [RetiredQuestionKind("Voice", reason: "")]).area(of: Midad.inkMuted)
        func ink(_ words: String, _ weight: Font.Weight?) throws -> CGFloat {
            try RenderedView(Text("\(Text(words).fontWeight(weight))").typeStyle(.caption)
                .foregroundStyle(Midad.inkMuted).background(Midad.raised)).area(of: Midad.inkMuted)
        }
        // `Voice` is about 79 square points in semibold and 67 in the caption's weight;
        // the reason is 338 and 286.
        let label = (semibold: try ink("Voice", .semibold), captionWeight: try ink("Voice", nil))
        let reason = (semibold: try ink(Self.voice.reason, .semibold), captionWeight: try ink(Self.voice.reason, nil))
        #expect(label.semibold > label.captionWeight && reason.semibold > reason.captionWeight, "\(label) \(reason)")
        #expect(abs(labelInk - label.semibold) < (label.semibold - label.captionWeight) / 2,
                "label \(labelInk), \(label)")
        #expect(abs(reasonInk - reason.captionWeight) < (reason.semibold - reason.captionWeight) / 2,
                "reason \(reasonInk), \(reason)")
    }

    /// The length row is the small segmented row: the chosen length is a segment as
    /// high as a small one and as wide as its words, not stretched across the bar.
    @Test func theLengthRowIsTheSmallSize() throws {
        let drawn = try bar()
        // The chosen segment's border is the only `lineStrong` on the bar.
        let chosen = try #require(drawn.bounds(of: Midad.lineStrong, tolerance: 2))
        #expect(abs(chosen.height - SegmentedRowSize.small.segmentHeight) < 0.5, "\(chosen)")
        #expect(chosen.width < 60, "\(chosen)")
    }

    /// The count ends the heading's line, at the bar's right edge. With nothing live
    /// and no length chosen, the count is the only ink on the bar.
    @Test func theCountEndsTheHeadingsLine() throws {
        let drawn = try bar(count: "Nothing", countLabel: "in scope", asks: Self.nothing, retired: [], length: 20)
        let count = try #require(drawn.bounds(of: Midad.ink))
        // Inside the bar's 16pt padding, on the first line.
        #expect(count.minY > 16 && count.maxY < 16 + 24, "\(count)")
        let label = try #require(drawn.bounds(of: Midad.inkMuted))
        #expect(count.maxX < label.maxX, "the muted words follow the count: \(count) \(label)")
        #expect(abs(label.maxX - (390 - 16)) < 2, "\(label)")
    }

    /// Top to bottom: the heading with the count after it, what the setup asks, the
    /// retired kinds, the hairline, the length row's label, and Start, asking or not.
    @Test func itsPartsReadDownInOrder() throws {
        for (asks, renamedAsks) in [(Self.live, SetupBarAsks.liveKinds(["Forms", "Tense", "Who the doer is"])),
                                    (Self.nothing, SetupBarAsks.nothing("Nothing — widen the choice"))] {
            let drawn = try bar(asks: asks)
            func part(_ changed: RenderedView) throws -> CGRect {
                try #require(drawn.difference(from: changed).bounds, "\(asks)")
            }
            let heading = try part(bar(heading: "What this setup asks", asks: asks))
            let count = try part(bar(count: "≈ 1,500", asks: asks))
            let asked = try part(bar(asks: renamedAsks))
            let retired = try part(bar(asks: asks, retired: [RetiredQuestionKind("Mood", reason: Self.voice.reason)]))
            let hairline = try #require(drawn.bounds(of: Midad.line, tolerance: 1))
            let length = try part(bar(asks: asks, lengthLabel: "How much"))
            let start = try part(bar(asks: asks, startLabel: "Begin"))
            #expect(abs(heading.minX - 16) < 2, "\(asks): \(heading)")
            #expect(heading.maxX < count.minX && count.minY < heading.maxY, "\(asks): \(heading) \(count)")
            #expect(heading.maxY < asked.minY, "\(asks): \(heading) \(asked)")
            #expect(asked.maxY < retired.minY, "\(asks): \(asked) \(retired)")
            #expect(retired.maxY < hairline.minY, "\(asks): \(retired) \(hairline)")
            #expect(hairline.minY < length.minY, "\(asks): \(hairline) \(length)")
            #expect(length.maxY < start.minY, "\(asks): \(length) \(start)")
        }
    }
}
