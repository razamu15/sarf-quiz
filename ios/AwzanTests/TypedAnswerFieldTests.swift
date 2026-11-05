// What the typed-answer field draws once checked: the word in the verdict's colours, never
// greyed, in a box at least 64pt high.

import SwiftUI
import Testing
@testable import Awzan

@MainActor
struct TypedAnswerFieldTests {
    private func checked(_ isRight: Bool) throws -> RenderedView {
        try RenderedView(TypedAnswerField("Your answer", text: .constant("تَدْرُسُ"), isRight: isRight) {}
            .frame(width: 300))
    }

    @Test func aRightAnswerIsDrawnOnCorrectSoft() throws {
        let right = try checked(true)
        #expect(right.contains(Midad.correctSoft))
        #expect(!right.contains(Midad.wrongSoft))
    }

    @Test func aWrongAnswerIsDrawnOnWrongSoft() throws {
        let wrong = try checked(false)
        #expect(wrong.contains(Midad.wrongSoft))
        #expect(!wrong.contains(Midad.correctSoft))
    }

    @Test func theBoxIsAtLeastSixtyFourPointsHigh() throws {
        #expect(try checked(true).size.height >= 64)
        let empty = try RenderedView(TypedAnswerBox(look: .idle) { Text("") }.frame(width: 300))
        #expect(empty.size.height >= 64)
    }
}
