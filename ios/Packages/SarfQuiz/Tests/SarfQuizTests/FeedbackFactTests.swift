// What a fact is made of: its kinds' saved names, its absent halves, and each maker's words from the glossary.

import Foundation
import SarfCore
import Testing
@testable import SarfQuiz

@Suite("Feedback facts")
struct FeedbackFactTests {
    /// A saved question stores each kind's raw value, so none can change.
    @Test func theKindsKeepTheirSavedNames() {
        #expect(FeedbackFactKind.form.rawValue == "form")
        #expect(FeedbackFactKind.tense.rawValue == "tense")
        #expect(FeedbackFactKind.voice.rawValue == "voice")
        #expect(FeedbackFactKind.irabState.rawValue == "irabState")
        #expect(FeedbackFactKind.doer.rawValue == "doer")
        #expect(FeedbackFactKind.bab.rawValue == "bab")
        #expect(FeedbackFactKind.meaning.rawValue == "meaning")
        #expect(FeedbackFactKind.derivedNounType.rawValue == "derivedNounType")
    }

    /// A half a fact lacks is saved as absent and comes back absent.
    @Test func anAbsentHalfStaysAbsentThroughSaving() throws {
        let feedback = Feedback(readings: [], word: "تَنْصُرُ", citation: "نَصَرَ يَنْصُرُ",
                                facts: [.meaning("to help"), .present], notes: ["a note"])
        let saved = try JSONEncoder().encode(feedback)
        #expect(try JSONDecoder().decode(Feedback.self, from: saved) == feedback)
        #expect(FeedbackFact.meaning("to help").arabic == nil)
    }

    /// Each maker says what the parse card's chip says.
    @Test func eachMakerSaysWhatItsChipSays() {
        #expect(FeedbackFact(form: .ii) == .formII)
        #expect(FeedbackFact(tense: .mudari) == .present)
        #expect(FeedbackFact(tense: .madi) == .past)
        #expect(FeedbackFact(tense: .amr) == .command)
        #expect(FeedbackFact(voice: .malum) == .maruf)
        #expect(FeedbackFact(voice: .majhul) == .majhul)
        #expect(FeedbackFact(irabState: .raf) == .marfu)
        #expect(FeedbackFact(irabState: .mabni) == .mabni)
        #expect(FeedbackFact(doer: .p3fs) == .doer("هِيَ", "she"))
        #expect(FeedbackFact(bab: .au) == .fathaDamma)
        #expect(FeedbackFact(verbMeaning: "to help") == .meaning("to help"))
        #expect(FeedbackFact(derivedNounType: .ismFail) == .ismFail)
        #expect(FeedbackFact(derivedNounType: .ismMaful) == .ismMaful)
        #expect(FeedbackFact(derivedNounType: .masdar) == .masdar)
    }
}
