// How an answer's verdict word is printed: `· missed` after a label, `missed` alone.

import Testing
@testable import Awzan

struct AnswerStateVerdictTextTests {
    @Test func theWordFollowsALabelOrStandsAlone() {
        #expect(AnswerState.missed.verdictText(followsLabel: true) == "· missed")
        #expect(AnswerState.missed.verdictText(followsLabel: false) == "missed")
    }

    @Test func onlyAMissedAnswerPrintsAWord() {
        for state in AnswerState.allCases where state != .missed {
            #expect(state.verdictText(followsLabel: true) == nil, "\(state)")
            #expect(state.verdictText(followsLabel: false) == nil, "\(state)")
        }
    }
}
