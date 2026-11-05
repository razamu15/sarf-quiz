// The typed-answer field: what can be checked, and what it draws: once checked the word in the
// verdict's colours, never greyed; the focus ring only while focused; a box at least 64pt high.

import SwiftUI
import Testing
@testable import Awzan

@MainActor
struct TypedAnswerFieldTests {
    private func checked(_ isRight: Bool) throws -> RenderedView {
        try RenderedView(TypedAnswerSample(typed: "تَدْرُسُ", isRight: isRight).frame(width: 300))
    }

    /// Return checks only a typed word, as Check stays disabled until there is one.
    @Test func onlyATypedWordCanBeChecked() {
        #expect(TypedAnswerField.canCheck("تَدْرُسُ"))
        #expect(TypedAnswerField.canCheck(" تَدْرُسُ "))
        #expect(!TypedAnswerField.canCheck(""))
        #expect(!TypedAnswerField.canCheck(" \n"))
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

    /// A checked field shows the word that was typed, in ink, not an empty box.
    @Test func aCheckedFieldShowsTheWord() throws {
        #expect(try checked(true).contains(Midad.ink))
        #expect(try checked(false).contains(Midad.ink))
    }

    /// The focus ring is 2pt of `ground`, then 2pt of `select`, outside the border:
    /// 3pt out from the focused box is solid, and from any other look see-through.
    @Test func onlyTheFocusedBoxDrawsTheFocusRing() throws {
        for look in TypedAnswerLook.allCases {
            let drawn = try RenderedView(
                TypedAnswerBox(look: look) { Text("") }.frame(width: 300).padding(Midad.space2)
            )
            let outside = CGPoint(x: Midad.space2 - 3, y: drawn.size.height / 2)
            #expect((drawn.pixel(at: outside).alpha == 255) == (look == .focused), "\(look)")
        }
    }

    @Test func theBoxIsAtLeastSixtyFourPointsHigh() throws {
        #expect(try checked(true).size.height >= 64)
        let empty = try RenderedView(TypedAnswerBox(look: .idle) { Text("") }.frame(width: 300))
        #expect(empty.size.height >= 64)
    }
}
