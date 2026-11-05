// Whether an answer shows a tick box, and what VoiceOver calls it, on a one-pick or a many-pick set.

import SwiftUI
import Testing
@testable import Awzan

struct AnswerPickingTests {
    /// The box is there before any tap, so a student sees that several may be right.
    @Test func aManySetShowsItsTickBoxUntilGraded() {
        let withBox = AnswerState.allCases.filter { AnswerPicking.many.showsTickBox(in: $0) }
        #expect(withBox == [.untouched, .picked])
    }

    @Test func aOneSetNeverShowsATickBox() {
        for state in AnswerState.allCases {
            #expect(!AnswerPicking.one.showsTickBox(in: state), "\(state)")
        }
    }

    @Test func aManyAnswerIsAToggleAndAOneAnswerAButton() {
        #expect(AnswerPicking.many.accessibilityTraits(in: .untouched) == .isToggle)
        #expect(AnswerPicking.one.accessibilityTraits(in: .untouched) == .isButton)
    }

    @Test func aPickedAnswerIsSelected() {
        #expect(AnswerPicking.many.accessibilityTraits(in: .picked) == [.isToggle, .isSelected])
        #expect(AnswerPicking.one.accessibilityTraits(in: .picked) == [.isButton, .isSelected])
    }

    /// A graded answer takes no taps, so it is neither a button nor a toggle.
    @Test func aGradedAnswerIsNoControl() {
        for picking in AnswerPicking.allCases {
            for state in AnswerState.allCases where state.isGraded {
                #expect(picking.accessibilityTraits(in: state) == [], "\(picking) \(state)")
            }
        }
    }
}
