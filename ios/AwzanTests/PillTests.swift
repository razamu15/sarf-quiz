// The pill's height: 30pt with its Arabic or without, so a row of pills is even; and a pill from its label draws as one from its words.

import SwiftUI
import Testing
@testable import Awzan

@MainActor
struct PillTests {
    @Test func everyPillIsThirtyPointsHigh() throws {
        let pills = [
            try RenderedView(Pill("Form I")),
            try RenderedView(Pill("present", arabic: "مُضَارِع")),
            try RenderedView(Pill("Tense", isTicked: true)),
            try RenderedView(Pill("past", arabic: "مَاضٍ", isTicked: true)),
        ]
        #expect(pills.map(\.size.height) == [30, 30, 30, 30])
    }

    /// A pill made from a PillLabel is the pill made from the same words.
    @Test func aPillFromItsLabelDrawsAsFromItsWords() throws {
        let fromLabel = try RenderedView(Pill(PillLabel("Sound", arabic: "سَالِم")))
        #expect(try fromLabel.difference(from: RenderedView(Pill("Sound", arabic: "سَالِم"))).area == 0)
        // The Arabic is drawn: the pill is wider than the English alone.
        #expect(fromLabel.size.width > (try RenderedView(Pill("Sound"))).size.width + 20)
        let english = try RenderedView(Pill(PillLabel("Forms I–IV")))
        #expect(try english.difference(from: RenderedView(Pill("Forms I–IV"))).area == 0)
    }
}
