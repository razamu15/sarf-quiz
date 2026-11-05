// What a drill card draws: the title's Arabic, a filled Start that a reason disables, the reason under it, and both pills.

import SwiftUI
import Testing
@testable import Awzan

@MainActor
struct DrillCardTests {
    private func card(arabic: String = "مُعْتَلّ", startDisabledReason: String?) -> some View {
        DrillCard(kicker: "Pick up where you left off", title: "Weak verbs", arabic: arabic,
                  description: "Hollow, defective and assimilated, mixed.",
                  length: "5 words", quizType: "Parse the word",
                  startLabel: "Start", startDisabledReason: startDisabledReason) {}
            .frame(width: 360)
    }

    /// An enabled Start is a 52pt bar of `action` across the card; a disabled one is
    /// `fill`. (Paper's `action` is also the title's ink, so the two are compared.)
    @Test func aReasonDisablesStart() throws {
        let ready = try RenderedView(card(startDisabledReason: nil))
        let off = try RenderedView(card(startDisabledReason: "No sound verb can be drawn for this drill."))
        #expect(ready.area(of: Midad.action) - off.area(of: Midad.action) > 10_000)
    }

    /// The title's Arabic is drawn beside it in muted ink.
    @Test func theTitlesArabicIsDrawn() throws {
        let withArabic = try RenderedView(card(startDisabledReason: nil))
        let without = try RenderedView(card(arabic: "", startDisabledReason: nil))
        let arabic = withArabic.area(of: Midad.inkMuted) - without.area(of: Midad.inkMuted)
        // About 210 square points at 28pt.
        #expect(arabic > 100, "\(arabic)")
    }

    @Test func theReasonIsPrintedUnderStart() throws {
        let ready = try RenderedView(card(startDisabledReason: nil))
        let off = try RenderedView(card(startDisabledReason: "No sound verb can be drawn for this drill."))
        // 8pt of spacing and a line of hint.
        #expect(off.size.height - ready.size.height > 20, "\(ready.size) \(off.size)")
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
                      startDisabledReason: "No sound verb can be drawn for this drill.") {}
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
