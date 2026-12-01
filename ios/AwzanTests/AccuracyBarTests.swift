// What an accuracy bar row and group draw: a fill proportional to the fraction, 0 and 1 at the edges, label and percentage columns that line up across a group, the detail under the label, a chevron only when it opens, and a stacked row at the largest text.

import SwiftUI
import Testing
@testable import Awzan

@MainActor
struct AccuracyBarTests {
    private func bar(_ fraction: Double, label: String = "Form", arabic: String? = nil,
                     percent: String = "50%", detail: String? = nil) -> AccuracyBar {
        AccuracyBar(id: label, label: label, arabic: arabic, fraction: fraction, percentText: percent, detail: detail)
    }

    private func row(_ bar: AccuracyBar, opens: Bool = false, size: DynamicTypeSize = .large) throws -> RenderedView {
        try RenderedView(AccuracyBarRow(bar, action: opens ? {} : nil).frame(width: 328)
            .environment(\.dynamicTypeSize, size))
    }

    /// A row whose columns are wide enough for any label or percentage a test swaps in, so changing
    /// one text does not move the rest.
    private func steadyRow(_ bar: AccuracyBar) throws -> RenderedView {
        let widest = self.bar(0, label: "A very wide label", arabic: "فَاعِلٌ", percent: "100%", detail: "100 of 1,000 right")
        return try RenderedView(AccuracyBarRow(bar, alignedWith: [widest, bar], action: nil).frame(width: 328))
    }

    // MARK: The fill

    /// The track is `fill`, so its width is where the row at 0 is `fill`; the gold is a share of it.
    @Test func theFillIsTheFractionOfTheTrack() throws {
        let track = try #require(row(bar(0)).bounds(of: Midad.fill)).width
        #expect(track > 100, "\(track)")
        for fraction in [0.25, 0.5, 0.75] {
            let gold = try #require(row(bar(fraction)).bounds(of: Midad.select)).width
            #expect(abs(gold - fraction * track) < 2, "\(fraction): \(gold) of \(track)")
        }
    }

    @Test func zeroDrawsNoGoldAndOneFillsTheTrack() throws {
        let empty = try row(bar(0))
        #expect(empty.bounds(of: Midad.select) == nil)
        let full = try row(bar(1))
        let gold = try #require(full.bounds(of: Midad.select))
        let track = try #require(empty.bounds(of: Midad.fill))
        #expect(abs(gold.width - track.width) < 2 && abs(gold.minX - track.minX) < 2, "\(gold) \(track)")
        // No `fill` is left showing past the gold.
        #expect(full.area(of: Midad.fill) < 20, "\(full.area(of: Midad.fill))")
    }

    // MARK: Alignment

    /// Where one bar's track starts and ends: where the group changes when its fraction goes 0 to 1.
    private func track(of index: Int, in bars: [AccuracyBar]) throws -> CGRect {
        func group(_ bars: [AccuracyBar]) throws -> RenderedView {
            try RenderedView(AccuracyBarGroup(bars).frame(width: 360))
        }
        let allEmpty = bars.map { bar(0, label: $0.label, arabic: $0.arabic, percent: $0.percentText, detail: $0.detail) }
        var oneFull = allEmpty
        oneFull[index] = bar(1, label: bars[index].label, arabic: bars[index].arabic,
                             percent: bars[index].percentText, detail: bars[index].detail)
        return try #require(group(oneFull).difference(from: group(allEmpty)).bounds)
    }

    private var unevenBars: [AccuracyBar] {
        [bar(0.9, label: "Form", percent: "9%"),
         bar(0.5, label: "Verb type", arabic: "فَاعِل", percent: "100%", detail: "12 of 31"),
         bar(0.2, label: "Tense", percent: "74%")]
    }

    @Test func tracksInAGroupStartAndEndTogether() throws {
        let bars = unevenBars
        let tracks = try bars.indices.map { try track(of: $0, in: bars) }
        for next in tracks.dropFirst() {
            #expect(abs(next.minX - tracks[0].minX) < 1 && abs(next.maxX - tracks[0].maxX) < 1, "\(tracks)")
        }
    }

    /// On their own the same rows start their tracks at different places, so the group is what lines them up.
    @Test func rowsOnTheirOwnDoNotAlign() throws {
        let starts = try unevenBars.map { try #require(row($0.withFraction(0)).bounds(of: Midad.fill)).minX }
        #expect(starts.max()! - starts.min()! > 10, "\(starts)")
    }

    @Test func aGroupSitsOnARaisedCardWithRowsInOrder() throws {
        let group = try RenderedView(AccuracyBarGroup(unevenBars).frame(width: 360))
        #expect(group.contains(Midad.raised) && group.contains(Midad.line))
        let first = try track(of: 0, in: unevenBars), last = try track(of: 2, in: unevenBars)
        #expect(last.minY > first.maxY, "\(first) \(last)")
    }

    // MARK: Words

    @Test func theDetailIsUnderTheLabelAndTheArabicAfterIt() throws {
        func drawn(label: String = "Form", arabic: String? = "فَاعِل", detail: String? = "12 of 31") throws -> RenderedView {
            try steadyRow(bar(0.5, label: label, arabic: arabic, detail: detail))
        }
        let base = try drawn()
        // "F" differs from "Form" only after its first letter, so this is where Form ends.
        let plain = try drawn(arabic: nil)
        let label = try #require(plain.difference(from: drawn(label: "F", arabic: nil)).bounds)
        let arabic = try #require(base.difference(from: drawn(arabic: "مَاضٍ")).bounds)
        let detail = try #require(base.difference(from: drawn(detail: "7 of 99")).bounds)
        #expect(arabic.minX > label.maxX - 1, "the Arabic after the label: \(label) \(arabic)")
        #expect(detail.minY > label.maxY - 2 && abs(detail.minX) < 3, "\(label) \(detail)")
    }

    /// A label wider than its column wraps to a second line instead of being cut short, and stops
    /// short of the track.
    @Test func aLongLabelWrapsToTwoLinesAndLeavesTheTrack() throws {
        let long = bar(0.5, label: "Which derivative it is · Form VII", percent: "100%")
        let blank = bar(0.5, label: " ", percent: "100%")
        // A fixed height, so a one-line and a two-line row compare at the same size.
        func drawn(_ bar: AccuracyBar) throws -> RenderedView {
            try RenderedView(AccuracyBarRow(bar, alignedWith: [long, blank], action: nil).frame(width: 328, height: 60))
        }
        let label = try #require(drawn(long).difference(from: drawn(blank)).bounds)
        let track = try #require(drawn(long).bounds(of: Midad.fill))
        let oneLine = try #require(drawn(bar(0.5, label: "Form", percent: "100%"))
            .difference(from: drawn(blank)).bounds).height
        // Two lines of ink are about one line's height and a line pitch (about 17pt) taller.
        #expect(label.height > oneLine + 10 && label.height < oneLine + 25, "two lines: \(label) against \(oneLine)")
        #expect(label.maxX < track.minX, "the label ends before the track: \(label) \(track)")
        #expect(label.width <= 0.45 * 328 + 1, "\(label)")
    }

    /// With a long label in the group, every track still starts and ends together.
    @Test func tracksStayAlignedWhenOneLabelWraps() throws {
        let bars = [bar(0.9, label: "Form", percent: "9%"),
                    bar(0.5, label: "Which derivative it is · Form VII", percent: "100%", detail: "12 of 31"),
                    bar(0.2, label: "Tense", percent: "74%")]
        let tracks = try bars.indices.map { try track(of: $0, in: bars) }
        for next in tracks.dropFirst() {
            #expect(abs(next.minX - tracks[0].minX) < 1 && abs(next.maxX - tracks[0].maxX) < 1, "\(tracks)")
        }
    }

    @Test func thePercentageIsAtTheRightEdge() throws {
        let drawn = try row(bar(0.5, percent: "50%"))
        // Ink is the label and the percentage; the percentage is the one at the right edge.
        let ink = try #require(drawn.bounds(of: Midad.ink))
        let track = try #require(drawn.bounds(of: Midad.fill))
        #expect(ink.maxX > track.maxX && abs(ink.maxX - 328) < 3, "\(ink) \(track)")
    }

    // MARK: Opening

    @Test func aChevronShowsOnlyWhenTheRowOpens() throws {
        let closed = try row(bar(0.5)), opens = try row(bar(0.5), opens: true)
        #expect(closed.bounds(of: Midad.inkFaint, tolerance: 4) == nil)
        let chevron = try #require(opens.bounds(of: Midad.inkFaint, tolerance: 4))
        #expect(abs(chevron.maxX - 328) < 2, "\(chevron)")
        let closedTrack = try #require(closed.bounds(of: Midad.fill)), opensTrack = try #require(opens.bounds(of: Midad.fill))
        #expect(opensTrack.maxX < closedTrack.maxX - 10, "the chevron takes room from the track")
    }

    /// A row that opens is a full tap target; one that only shows a number is compact, and a
    /// detail line or an Arabic word makes it as tall as they need.
    @Test func aRowThatOpensIsAtLeastAsTallAsATapAndOneThatDoesNotIsCompact() throws {
        #expect(try row(bar(0.5), opens: true).size.height >= Midad.tapTarget - 0.01)
        let compact = try row(bar(0.5)).size.height
        #expect(compact >= AccuracyBarRow.compactMinHeight - 0.01 && compact < 36, "\(compact)")
        let detailed = try row(bar(0.5, detail: "12 of 31")).size.height
        #expect(detailed > compact, "\(detailed) against \(compact)")
    }

    /// Rows in a group are 8pt apart: an English-only bar is 40pt from the next.
    @Test func aGroupOfCompactRowsIsFortyPointsAPart() throws {
        let one = try RenderedView(AccuracyBarGroup([bar(0.5)]).frame(width: 360)).size.height
        let three = try RenderedView(AccuracyBarGroup([bar(0.5), bar(0.5, label: "Tense"), bar(0.5, label: "Mood")])
            .frame(width: 360)).size.height
        #expect(abs((three - one) / 2 - 40) < 0.5, "\(one) \(three)")
    }

    // MARK: Largest text

    /// At the accessibility sizes the label stacks over the track, and nothing runs past the card.
    @Test func atTheLargestTextTheLabelStacksOverTheTrack() throws {
        let tall = bar(0.5, label: "Verb type", arabic: "فَاعِل", percent: "100%", detail: "12 of 31")
        let drawn = try row(tall, opens: true, size: .accessibility5)
        let label = try #require(drawn.difference(from: row(bar(0.5, label: "Tense", arabic: "فَاعِل", percent: "100%", detail: "12 of 31"),
                                                            opens: true, size: .accessibility5)).bounds)
        let track = try #require(drawn.bounds(of: Midad.fill))
        #expect(label.maxY < track.minY + 1, "the label over the track: \(label) \(track)")
        #expect(track.width > 60, "the track is not squeezed: \(track)")
        for color in [Midad.ink, Midad.inkMuted, Midad.inkFaint] {
            if let bounds = drawn.bounds(of: color) {
                #expect(bounds.minX >= 0 && bounds.maxX <= 328, "\(bounds)")
            }
        }
        // The group at the same size is as wide as its card.
        let group = try RenderedView(AccuracyBarGroup([tall, tall]).frame(width: 360).environment(\.dynamicTypeSize, .accessibility5))
        #expect(group.size.width == 360)
    }
}

private extension AccuracyBar {
    func withFraction(_ fraction: Double) -> AccuracyBar {
        AccuracyBar(id: id, label: label, arabic: arabic, fraction: fraction, percentText: percentText, detail: detail)
    }
}
