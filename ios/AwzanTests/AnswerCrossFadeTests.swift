// The answer's cross-fade: 120ms for an answer, nothing under reduced motion or for a chip that is choosing.

import SwiftUI
import Testing
@testable import Awzan

struct AnswerCrossFadeTests {
    @Test func anAnswersStateCrossFadesIn120ms() {
        for state in AnswerState.allCases {
            #expect(AnswerCrossFade.animation(for: state, reduceMotion: false) == .easeOut(duration: 0.12))
        }
    }

    /// Reduced motion drops the transition and puts nothing in its place.
    @Test func reducedMotionDropsTheFade() {
        for state in AnswerState.allCases {
            #expect(AnswerCrossFade.animation(for: state, reduceMotion: true) == nil)
        }
    }

    @Test func aViewThatIsNotAnAnswerDoesNotFade() {
        #expect(AnswerCrossFade.animation(for: nil, reduceMotion: false) == nil)
    }
}
