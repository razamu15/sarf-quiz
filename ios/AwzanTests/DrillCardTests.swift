// What a drill card draws: every text it is given, top to bottom in order, the title's Arabic beside it, a filled Start that a reason disables, the reason under it, and both pills.

import SwiftUI
import Testing
@testable import Awzan

@MainActor
struct DrillCardTests {
    private static let reason = "No sound verb can be drawn for this drill."

    private func card(
        kicker: String = "Pick up where you left off",
        title: String = "Weak verbs",
        arabic: String = "مُعْتَلّ",
        description: String = "Hollow, defective and assimilated, mixed.",
        length: String = "5 words",
        quizType: String = "Parse the word",
        startLabel: String = "Start",
        startDisabledReason: String?
    ) -> some View {
        DrillCard(kicker: kicker, title: title, arabic: arabic, description: description,
                  length: length, quizType: quizType,
                  startLabel: startLabel, startDisabledReason: startDisabledReason) {}
            .frame(width: 360)
    }

    /// An enabled Start is a 52pt bar of `action` across the card; a disabled one is
    /// `fill`. (Paper's `action` is also the title's ink, so the two are compared.)
    @Test func aReasonDisablesStart() throws {
        let ready = try RenderedView(card(startDisabledReason: nil))
        let off = try RenderedView(card(startDisabledReason: Self.reason))
        #expect(ready.area(of: Midad.action) - off.area(of: Midad.action) > 10_000)
    }

    /// The title's Arabic is drawn after it, on its line, in muted ink.
    @Test func theTitlesArabicIsDrawnBesideIt() throws {
        let withArabic = try RenderedView(card(startDisabledReason: nil))
        let without = try RenderedView(card(arabic: "", startDisabledReason: nil))
        let arabicInk = withArabic.area(of: Midad.inkMuted) - without.area(of: Midad.inkMuted)
        // About 210 square points at 28pt.
        #expect(arabicInk > 100, "\(arabicInk)")
        let title = try #require(withArabic.difference(from: RenderedView(card(title: "Weak roots",
                                                                              startDisabledReason: nil))).bounds)
        let arabic = try #require(withArabic.difference(from: RenderedView(card(arabic: "سَالِم",
                                                                               startDisabledReason: nil))).bounds)
        #expect(title.minX < arabic.minX, "the Arabic after the title: \(title) \(arabic)")
        #expect(arabic.minY < title.maxY && arabic.maxY > title.minY, "on one line: \(title) \(arabic)")
    }

    /// The reason is a line of its own under Start.
    @Test func theReasonIsPrintedUnderStart() throws {
        let ready = try RenderedView(card(startDisabledReason: nil))
        let off = try RenderedView(card(startDisabledReason: Self.reason))
        // 8pt of spacing and a line of hint.
        #expect(off.size.height - ready.size.height > 20, "\(ready.size) \(off.size)")
        let start = try #require(off.difference(from: RenderedView(card(startLabel: "Begin",
                                                                        startDisabledReason: Self.reason))).bounds)
        let printed = try #require(off.difference(from: RenderedView(card(
            startDisabledReason: "No weak verb can be drawn for this drill."))).bounds)
        #expect(start.maxY < printed.minY, "\(start) \(printed)")
    }

    /// Top to bottom: the kicker, the title, the description, the two pills side by side,
    /// and Start, whether it can start or not.
    @Test func itsPartsReadDownInOrder() throws {
        for reason in [nil, Self.reason] {
            func drawn(kicker: String = "Pick up where you left off", title: String = "Weak verbs",
                       description: String = "Hollow and defective.", length: String = "5 words",
                       quizType: String = "Parse the word", startLabel: String = "Start") throws -> RenderedView {
                try RenderedView(card(kicker: kicker, title: title, description: description, length: length,
                                      quizType: quizType, startLabel: startLabel, startDisabledReason: reason))
            }
            let original = try drawn()
            func part(_ changed: RenderedView) throws -> CGRect {
                try #require(original.difference(from: changed).bounds, "\(String(describing: reason))")
            }
            let kicker = try part(drawn(kicker: "Pick up where you stopped"))
            let title = try part(drawn(title: "Weak roots"))
            let description = try part(drawn(description: "Hollow and assimilated."))
            let length = try part(drawn(length: "6 words"))
            let quizType = try part(drawn(quizType: "Parse the verb"))
            let start = try part(drawn(startLabel: "Begin"))
            #expect(kicker.maxY < title.minY, "\(kicker) \(title)")
            #expect(title.maxY < description.minY, "\(title) \(description)")
            #expect(description.maxY < length.minY, "\(description) \(length)")
            #expect(length.minX < quizType.minX && quizType.minY < length.maxY, "\(length) \(quizType)")
            #expect(max(length.maxY, quizType.maxY) < start.minY, "\(length) \(quizType) \(start)")
        }
    }

    /// Two pills in `fill`, 30pt high and about 70pt and 115pt wide, less their text.
    @Test func bothPillsAreDrawn() throws {
        let drawn = try RenderedView(card(startDisabledReason: nil))
        #expect(drawn.area(of: Midad.fill, tolerance: 2) > 3_800)
    }

    /// The length's pill comes first. With no title, an empty second pill and Start
    /// disabled, the length's words are the only ink, 10pt into a pill at the card's
    /// 20pt edge.
    @Test func theLengthsPillComesFirst() throws {
        let drawn = try RenderedView(
            DrillCard(kicker: "Start here", title: "", arabic: "سَالِم", description: "No weak letters.",
                      length: "5 words", quizType: "", startLabel: "Start",
                      startDisabledReason: Self.reason) {}
                .frame(width: 360)
        )
        let words = try #require(drawn.bounds(of: Midad.ink))
        #expect(abs(words.minX - 30) < 3, "\(words)")
    }

    @Test func theCardIsRaisedAndBorderedInLine() throws {
        let drawn = try RenderedView(card(startDisabledReason: nil))
        #expect(drawn.contains(Midad.raised, tolerance: 1))
        #expect(drawn.contains(Midad.line, tolerance: 1))
    }
}
