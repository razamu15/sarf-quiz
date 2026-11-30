// What the setup bar draws: the one collapsed line and its note, the open panel (a tick per live kind or the nothing line, a semibold label and a lighter reason per retired kind), the small length row beside Start, and their order.

import SwiftUI
import Testing
@testable import Awzan

@MainActor
struct SetupBarTests {
    private static let voice = RetiredQuestionKind("Voice", reason: "only one voice reachable")
    private static let mood = RetiredQuestionKind("Iʿrāb", reason: "iʿrāb needs the muḍāriʿ in more than one state")
    private static let tense = RetiredQuestionKind("Tense", reason: "only one tense selected")
    private static let live = SetupBarAsks.liveKinds(named: ["Form", "Tense", "Who the doer can be"])
    private static let nothing = SetupBarAsks.nothing("Nothing — widen the selection")

    private func bar(
        heading: String = "This setup asks",
        count: String = "≈ 1,400",
        countLabel: String = "words",
        asks: SetupBarAsks = SetupBarTests.live,
        retired: [RetiredQuestionKind] = [SetupBarTests.voice],
        notAsked: String? = "1 not asked",
        isExpanded: Bool = true,
        lengthLabel: String = "How many",
        length: Int = 10,
        startLabel: String = "Start",
        width: CGFloat = 390
    ) throws -> RenderedView {
        try RenderedView(
            SetupBar(heading: heading, count: count, countLabel: countLabel,
                     asks: asks, retired: retired, notAsked: notAsked,
                     disclosure: SetupBarDisclosureWords(expanded: "Expanded", collapsed: "Collapsed", hint: "Hint"),
                     isExpanded: .constant(isExpanded),
                     lengthLabel: lengthLabel,
                     lengths: [Segment(5, english: "5"), Segment(10, english: "10")],
                     length: .constant(length),
                     startLabel: startLabel) {}
                .frame(width: width)
        )
    }

    /// Each live kind has its own tick in `correct`; with nothing live there is no tick,
    /// and the line is in `wrong`.
    @Test func eachLiveKindIsTickedAndNothingIsSaidInWrong() throws {
        let oneKind = try bar(asks: .liveKinds(named: ["Form"]))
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
            try #require(drawn.difference(from: bar(asks: .liveKinds(named: labels))).bounds, "\(labels)")
        }
        #expect(kinds[0].minX < kinds[1].minX && kinds[1].minX < kinds[2].minX, "\(kinds)")
    }

    /// Start is a 52pt box of `action` beside the length row while something is live, and
    /// `fill` when nothing is. (Paper's `action` is also the count's ink.)
    @Test func startIsDisabledWhenNothingIsLive() throws {
        let asking = try bar(asks: Self.live)
        let empty = try bar(asks: Self.nothing)
        #expect(asking.area(of: Midad.action) - empty.area(of: Midad.action) > 6_000)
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

    /// Open, the count follows the heading and the chevron ends the line, at the bar's
    /// right edge. With nothing live and no length chosen, the count is the only ink
    /// on the bar.
    @Test func theCountEndsTheHeadingsLine() throws {
        let drawn = try bar(count: "Nothing", countLabel: "in scope", asks: Self.nothing, retired: [], length: 20)
        let count = try #require(drawn.bounds(of: Midad.ink))
        // Inside the bar's 16pt side padding, on the first line: 4pt down, 44pt high.
        #expect(count.minY > 4 && count.maxY < 4 + 44, "\(count)")
        let label = try #require(drawn.bounds(of: Midad.inkMuted))
        #expect(count.maxX < label.maxX, "the muted words follow the count: \(count) \(label)")
        // The chevron is the muted ink furthest right.
        #expect(abs(label.maxX - (390 - 16)) < 2.5, "\(label)")
    }

    /// Top to bottom: the heading with the count after it, what the setup asks, the
    /// retired kinds, the hairline, then the length row with Start to its right, asking
    /// or not.
    @Test func itsPartsReadDownInOrder() throws {
        for (asks, renamedAsks) in [(Self.live, SetupBarAsks.liveKinds(named: ["Forms", "Tense", "Who the doer is"])),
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
            let chosen = try #require(drawn.bounds(of: Midad.lineStrong, tolerance: 2))
            let start = try part(bar(asks: asks, startLabel: "Begin"))
            #expect(abs(heading.minX - 16) < 2, "\(asks): \(heading)")
            #expect(heading.maxX < count.minX && count.minY < heading.maxY, "\(asks): \(heading) \(count)")
            #expect(heading.maxY < asked.minY, "\(asks): \(heading) \(asked)")
            #expect(asked.maxY < retired.minY, "\(asks): \(asked) \(retired)")
            #expect(retired.maxY < hairline.minY, "\(asks): \(retired) \(hairline)")
            #expect(hairline.minY < chosen.minY, "\(asks): \(hairline) \(chosen)")
            #expect(chosen.maxX < start.minX, "\(asks): \(chosen) \(start)")
        }
    }

    // MARK: Collapsed

    /// Closed, the bar is a 44pt line and a 52pt Start row, and well under half what the
    /// open panel takes; open, it grows by the kinds and reasons.
    @Test func closedTheBarIsTwoRows() throws {
        let closed = try bar(isExpanded: false)
        let open = try bar(isExpanded: true)
        // 4 above, 44 for the line, 52 for Start, 12 below.
        #expect(abs(closed.size.height - 112) < 0.5, "\(closed.size)")
        #expect(open.size.height > closed.size.height + 60, "\(closed.size) \(open.size)")
    }

    /// Closed, no kind is ticked and no reason is printed; the muted words are the line
    /// and the chevron only.
    @Test func closedTheBarTicksNothing() throws {
        let closed = try bar(retired: [Self.voice, Self.mood], isExpanded: false)
        let open = try bar(retired: [Self.voice, Self.mood], isExpanded: true)
        #expect(!closed.contains(Midad.correct, tolerance: 4))
        #expect(open.contains(Midad.correct, tolerance: 4))
    }

    /// The line reads the count, then each kind in the order given.
    @Test func theClosedLineReadsTheCountThenEachKindInOrder() throws {
        let kinds = ["Form", "Tense", "Voice"]
        let drawn = try bar(asks: .liveKinds(named: kinds), notAsked: nil, isExpanded: false)
        let renamed = [["Forms", "Tense", "Voice"], ["Form", "Tenses", "Voice"], ["Form", "Tense", "Voices"]]
        let changed = try renamed.map { labels in
            try #require(drawn.difference(from: bar(asks: .liveKinds(named: labels), notAsked: nil, isExpanded: false)).bounds,
                         "\(labels)")
        }
        let count = try #require(drawn.difference(from: bar(count: "≈ 1,500", asks: .liveKinds(named: kinds),
                                                            notAsked: nil, isExpanded: false)).bounds)
        #expect(count.minX < changed[0].minX, "\(count) \(changed)")
        #expect(changed[0].minX < changed[1].minX && changed[1].minX < changed[2].minX, "\(changed)")
    }

    /// A long line stays one line and truncates; the note after it is still drawn.
    @Test func aLongClosedLineTruncatesButKeepsItsNote() throws {
        let long = SetupBarAsks.liveKinds(named: ["Pick the derivative", "Which derivative it is", "Which form it is from",
                                           "Pick the verb from its meaning"])
        let short = try bar(notAsked: "2 not asked", isExpanded: false)
        let drawn = try bar(asks: long, notAsked: "2 not asked", isExpanded: false)
        #expect(abs(drawn.size.height - short.size.height) < 0.5, "\(drawn.size) \(short.size)")
        let note = try #require(drawn.difference(from: bar(asks: long, notAsked: "3 not asked", isExpanded: false)).bounds)
        // Inside the bar's 16pt edge, before the chevron.
        #expect(note.maxX < 390 - 16, "\(note)")
    }

    /// With nothing to ask the closed line is the nothing line, in `wrong`, and the
    /// not-asked note and the count are not drawn.
    @Test func closedWithNothingTheLineIsAloneInWrong() throws {
        let withNote = try bar(count: "Nothing", countLabel: "in scope", asks: Self.nothing,
                               notAsked: "3 not asked", isExpanded: false)
        let withoutNote = try bar(count: "≈ 9", countLabel: "in scope", asks: Self.nothing,
                                  notAsked: nil, isExpanded: false)
        #expect(try withNote.difference(from: withoutNote).area == 0)
        let asking = try bar(isExpanded: false)
        #expect(withNote.area(of: Midad.wrong, tolerance: 2) - asking.area(of: Midad.wrong, tolerance: 2) > 20)
    }

    /// The length segments and Start share one line: Start's label sits to the right of the
    /// chosen segment, centred on it.
    @Test func theLengthRowAndStartShareALine() throws {
        let drawn = try bar(isExpanded: false)
        let chosen = try #require(drawn.bounds(of: Midad.lineStrong, tolerance: 2))
        let start = try #require(drawn.difference(from: bar(isExpanded: false, startLabel: "Begin")).bounds)
        #expect(start.minX > chosen.maxX, "\(chosen) \(start)")
        #expect(abs(start.midY - chosen.midY) < 18, "\(chosen) \(start)")
        // The first line is above both.
        let line = try #require(drawn.difference(from: bar(count: "≈ 1,500", isExpanded: false)).bounds)
        #expect(line.maxY < chosen.minY, "\(line) \(chosen)")
    }

    /// At the largest text size the length row and Start stack, and nothing is clipped
    /// off the right edge.
    @Test func atTheLargestTextSizeTheControlsStack() throws {
        func drawn(_ size: DynamicTypeSize) throws -> RenderedView {
            try RenderedView(
                SetupBar(heading: "This setup asks", count: "≈ 1,400", countLabel: "words", asks: Self.live,
                         retired: [Self.voice], notAsked: "1 not asked",
                         disclosure: SetupBarDisclosureWords(expanded: "E", collapsed: "C", hint: "H"),
                         isExpanded: .constant(false), lengthLabel: "How many",
                         lengths: [Segment(5, english: "5"), Segment(10, english: "10"),
                                   Segment(20, english: "20"), Segment(0, english: "∞")],
                         length: .constant(10), startLabel: "Start") {}
                    .frame(width: 390).environment(\.dynamicTypeSize, size))
        }
        let normal = try drawn(.large)
        let huge = try drawn(.accessibility5)
        #expect(huge.size.height > normal.size.height + 52, "\(normal.size) \(huge.size)")
    }
}
