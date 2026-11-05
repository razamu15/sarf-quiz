// The pill's height: 30pt with its Arabic or without, so a row of pills is even.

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
}
