// How a question's feedback is laid out on the answer sheet: the form beside the verb, the bāb as a note, the rest in the line.

import Testing
@testable import SarfQuiz
@testable import Awzan

@MainActor
@Suite("The answer sheet's facts")
struct QuizModelSheetFactsTests {
    private func feedback(facts: [FeedbackFact], notes: [String]) -> Feedback {
        Feedback(readings: [], word: "تَنْصُرُ", citation: "نَصَرَ يَنْصُرُ", facts: facts, notes: notes)
    }

    /// The form leaves the line for the headline, and the bāb becomes the first note.
    @Test func theFormGoesInTheHeadlineAndTheBabBecomesANote() {
        let facts = QuizModel.answerSheetFacts(of: feedback(
            facts: [.formI, .present, .maruf, .marfu, .she, .fathaDamma],
            notes: ["One written form, several readings: doer."]))
        #expect(facts.word == "تَنْصُرُ")
        #expect(facts.source == "from نَصَرَ يَنْصُرُ · Form I")
        #expect(facts.line == [AnswerSheetFact(arabic: "مُضَارِع", english: "present"),
                               AnswerSheetFact(arabic: "مَعْرُوف", english: "maʿrūf"),
                               AnswerSheetFact(arabic: "مَرْفُوع", english: "marfūʿ"),
                               AnswerSheetFact(arabic: "هِيَ", english: "she")])
        #expect(facts.notes == ["It follows نَصَرَ يَنْصُرُ, fatḥa / ḍamma.",
                                "One written form, several readings: doer."])
    }

    /// A fact with one half keeps it absent in the line.
    @Test func aMeaningHasNoArabic() {
        let facts = QuizModel.answerSheetFacts(of: feedback(facts: [.formI, .meaning("to help")], notes: []))
        #expect(facts.line == [AnswerSheetFact(arabic: nil, english: "to help")])
        #expect(facts.notes.isEmpty)
    }

    /// Facts with no form give a source with no form named.
    @Test func noFormMeansNoFormInTheSource() {
        let facts = QuizModel.answerSheetFacts(of: feedback(facts: [.ismFail], notes: []))
        #expect(facts.source == "from نَصَرَ يَنْصُرُ")
        #expect(facts.line == [AnswerSheetFact(arabic: "اسْم فَاعِل", english: "doer noun")])
    }
}
