// The typed-answer field's four looks: which one it is in, and the colours and shadow of each.
// The expected looks are bundle.css's `.sq-input` states.

import SwiftUI
import Testing
@testable import Awzan

struct TypedAnswerLookTests {
    @Test func beforeCheckingFocusDecidesTheLook() {
        #expect(TypedAnswerLook.current(isFocused: false, isRight: nil) == .idle)
        #expect(TypedAnswerLook.current(isFocused: true, isRight: nil) == .focused)
    }

    /// A checked field keeps its verdict even while it still has focus.
    @Test func onceCheckedTheVerdictDecidesTheLook() {
        for isFocused in [true, false] {
            #expect(TypedAnswerLook.current(isFocused: isFocused, isRight: true) == .correct)
            #expect(TypedAnswerLook.current(isFocused: isFocused, isRight: false) == .wrong)
        }
    }

    @Test func onlyTheVerdictsAreChecked() {
        #expect(TypedAnswerLook.allCases.filter(\.isChecked) == [.correct, .wrong])
    }

    @Test func eachLookHasItsFill() {
        #expect(TypedAnswerLook.idle.fill == Midad.raised)
        #expect(TypedAnswerLook.focused.fill == Midad.raised)
        #expect(TypedAnswerLook.correct.fill == Midad.correctSoft)
        #expect(TypedAnswerLook.wrong.fill == Midad.wrongSoft)
    }

    @Test func eachLookHasItsBorder() {
        #expect(TypedAnswerLook.idle.borderColor == Midad.lineStrong)
        #expect(TypedAnswerLook.focused.borderColor == Midad.selectLine)
        #expect(TypedAnswerLook.correct.borderColor == Midad.correct)
        #expect(TypedAnswerLook.wrong.borderColor == Midad.wrong)
    }

    @Test func onlyAFocusedFieldCastsTheFocusRing() {
        #expect(ShadowLayers(TypedAnswerLook.focused.shadow) == ShadowLayers(.focusRing))
        for look in TypedAnswerLook.allCases where look != .focused {
            #expect(look.shadow == nil, "\(look)")
        }
    }
}
