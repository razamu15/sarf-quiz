// The right answer's word: what is read before it in the sign ink, the word itself uncoloured, in one run of text.

import SwiftUI
import Testing
@testable import Awzan

@MainActor
struct WhyRightAnswersTests {
    private func text(lead: String?) -> AttributedString {
        WhyRightAnswers.withItsLead(WhyCardRightAnswer(name: "manṣūb", isPicked: true, status: "you picked this", lead: lead,
                                                       word: "تُسَامِي", meaning: nil))
    }

    @Test func thePronounAndTheParticleTakeTheInk() {
        let whole = text(lead: "أَنْتِ لَنْ")
        #expect(String(whole.characters) == "أَنْتِ لَنْ تُسَامِي")
        let inked = whole.runs.filter { $0.swiftUI.foregroundColor == Midad.sign }
        #expect(inked.map { String(whole[$0.range].characters) } == ["أَنْتِ لَنْ"])
    }

    @Test func aWordAloneIsUncoloured() {
        let whole = text(lead: nil)
        #expect(String(whole.characters) == "تُسَامِي")
        #expect(whole.runs.allSatisfy { $0.swiftUI.foregroundColor == nil })
    }
}
