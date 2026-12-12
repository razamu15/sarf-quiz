// The right answer's word: what is read before it in the sign ink, the word itself uncoloured, in one run of text.

import SwiftUI
import Testing
@testable import Awzan

@MainActor
struct WhyRightAnswersTests {
    private func text(pronoun: String?, particle: String?) -> AttributedString {
        WhyRightAnswers.withItsLead(WhyCardRightAnswer(name: "manṣūb", isPicked: true, status: "you picked this",
                                                       pronoun: pronoun, particle: particle, word: "تُسَامِي", meaning: nil))
    }

    @Test func thePronounAndTheParticleTakeTheInk() {
        let whole = text(pronoun: "أَنْتِ", particle: "لَنْ")
        #expect(String(whole.characters) == "أَنْتِ لَنْ تُسَامِي")
        let inked = whole.runs.filter { $0.swiftUI.foregroundColor == Midad.sign }
        #expect(inked.map { String(whole[$0.range].characters) } == ["أَنْتِ لَنْ"])
    }

    @Test func aWordAloneIsUncoloured() {
        let whole = text(pronoun: nil, particle: nil)
        #expect(String(whole.characters) == "تُسَامِي")
        #expect(whole.runs.allSatisfy { $0.swiftUI.foregroundColor == nil })
    }
}
