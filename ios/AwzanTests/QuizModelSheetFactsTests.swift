// How a question's feedback is laid out on the answer sheet: the root and verbs under the word, the bāb as a note, the rest in the grid under their row names.

import Testing
@testable import SarfQuiz
@testable import Awzan

@MainActor
@Suite("The answer sheet's facts")
struct QuizModelSheetFactsTests {
    private func feedback(word: String = "تَنْصُرُ", citation: String = "نَصَرَ يَنْصُرُ", facts: [FeedbackFact],
                          notes: [String] = []) -> Feedback {
        Feedback(readings: [], word: word, citation: citation, facts: facts, notes: notes)
    }

    /// تَنْصُرُ, Form I: the root's tiles and the verb with its form under the word, the
    /// bāb as the first note, and the grid in the parse card's row order, each under its
    /// row's name.
    @Test func aFormIWordHasItsRootAndVerb() {
        let facts = QuizModel.answerSheetFacts(of: feedback(
            facts: [.root("نصر"), .formI, .present, .maruf, .marfu, .she, .fathaDamma],
            notes: ["One written form, several readings: doer."]), doerRowName: .pronoun)
        #expect(facts.word == "تَنْصُرُ")
        #expect(facts.sourceLines == [
            AnswerSheetSourceLine("Root", .rootLetters(["ن", "ص", "ر"])),
            AnswerSheetSourceLine("Verb", .text("نَصَرَ يَنْصُرُ · Form I")),
        ])
        #expect(facts.grid == [AnswerSheetFact(label: "Tense", arabic: "مُضَارِع", english: "present"),
                               AnswerSheetFact(label: "Iʿrāb", arabic: "مَرْفُوع", english: "marfūʿ"),
                               AnswerSheetFact(label: "Voice", arabic: "مَعْرُوف", english: "maʿrūf"),
                               AnswerSheetFact(label: "Pronoun", arabic: "هِيَ", english: "she")])
        #expect(facts.notes == ["It follows نَصَرَ يَنْصُرُ, fatḥa / ḍamma.",
                                "One written form, several readings: doer."])
    }

    /// يُقَدِّمَانِ, Form II: the root's tiles and the verb with its form, as a Form I word.
    @Test func aFormIIWordHasItsRootAndVerb() {
        let facts = QuizModel.answerSheetFacts(of: feedback(
            word: "يُقَدِّمَانِ", citation: "قَدَّمَ يُقَدِّمُ",
            facts: [.root("قدم"), .formII, .present, .maruf, .marfu, .they2m]), doerRowName: .pronoun)
        #expect(facts.sourceLines == [
            AnswerSheetSourceLine("Root", .rootLetters(["ق", "د", "م"])),
            AnswerSheetSourceLine("Verb", .text("قَدَّمَ يُقَدِّمُ · Form II")),
        ])
    }

    /// An answer saved before the root was shown has no Root line.
    @Test func anAnswerSavedBeforeRootsWereShownHasNoRootLine() {
        let facts = QuizModel.answerSheetFacts(of: feedback(facts: [.formI, .present, .maruf, .marfu, .she]),
                                               doerRowName: .pronoun)
        #expect(facts.sourceLines == [AnswerSheetSourceLine("Verb", .text("نَصَرَ يَنْصُرُ · Form I"))])
    }

    /// The doer's fact takes the doer row's name.
    @Test func theDoersFactTakesTheDoerRowsName() {
        let facts = QuizModel.answerSheetFacts(of: feedback(facts: [.formI, .she]), doerRowName: .subject)
        #expect(facts.grid == [AnswerSheetFact(label: "Subject", arabic: "هِيَ", english: "she")])
    }

    /// A meaning is named Meaning, and keeps its Arabic absent.
    @Test func aMeaningIsNamedAndHasNoArabic() {
        let facts = QuizModel.answerSheetFacts(of: feedback(facts: [.formI, .meaning("to help")]), doerRowName: .pronoun)
        #expect(facts.grid == [AnswerSheetFact(label: "Meaning", arabic: nil, english: "to help")])
        #expect(facts.notes.isEmpty)
    }

    /// Facts with no form give a verb line with no form named; a derived noun's kind has no name.
    @Test func noFormMeansNoFormInTheVerbLine() {
        let facts = QuizModel.answerSheetFacts(of: feedback(facts: [.ismFail]), doerRowName: .pronoun)
        #expect(facts.sourceLines == [AnswerSheetSourceLine("Verb", .text("نَصَرَ يَنْصُرُ"))])
        #expect(facts.grid == [AnswerSheetFact(label: nil, arabic: "اسْم فَاعِل", english: "doer noun")])
    }
}
