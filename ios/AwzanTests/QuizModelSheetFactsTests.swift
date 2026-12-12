// How a question's feedback is laid out on the answer sheet: the root and verb beside the word, the pronoun's parts under it, the rest in the grid under their row names.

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

    /// تَنْصُرُ, Form I: the root's tiles and the verb with its form and bāb beside the
    /// word, the pronoun's parts under it, and the grid reading tense, voice, iʿrāb.
    @Test func aFormIWordHasItsRootVerbAndBab() {
        let facts = QuizModel.answerSheetFacts(of: feedback(
            facts: [.root("نصر"), .formI, .present, .maruf, .marfu, .she, .feminine, .singular, .thirdPerson, .fathaDamma],
            notes: ["a note"]), doerRowName: .pronoun)
        #expect(facts.word == "تَنْصُرُ")
        #expect(facts.pronounParts == [AnswerSheetPronounParts(gender: "feminine", number: "singular", person: "3rd person")])
        #expect(facts.source == .sample(root: ["ن", "ص", "ر"], verb: "نَصَرَ يَنْصُرُ", note: "Form I · bāb نَصَرَ يَنْصُرُ"))
        #expect(facts.grid == [AnswerSheetFact(label: "Tense", arabic: "مُضَارِع", english: "present"),
                               AnswerSheetFact(label: "Voice", arabic: "مَعْرُوف", english: "maʿrūf"),
                               AnswerSheetFact(label: "Iʿrāb", arabic: "مَرْفُوع", english: "marfūʿ")])
        #expect(facts.notes == ["a note"])
    }

    /// يُقَدِّمَانِ, Form II: its form alone under the verb, with no bāb.
    @Test func aFormIIWordHasItsRootAndVerb() {
        let facts = QuizModel.answerSheetFacts(of: feedback(
            word: "يُقَدِّمَانِ", citation: "قَدَّمَ يُقَدِّمُ",
            facts: [.root("قدم"), .formII, .present, .maruf, .marfu, .they2m, .masculine, .dual, .thirdPerson]),
            doerRowName: .pronoun)
        #expect(facts.pronounParts == [AnswerSheetPronounParts(gender: "masculine", number: "dual", person: "3rd person")])
        #expect(facts.source == .sample(root: ["ق", "د", "م"], verb: "قَدَّمَ يُقَدِّمُ", note: "Form II"))
    }

    /// تَنْصُرُ is هِيَ and أَنْتَ: the parts of each, in the feedback's order, the person said short.
    @Test func aWordThatIsTwoPronounsHasThePartsOfEach() {
        let facts = QuizModel.answerSheetFacts(of: feedback(
            facts: [.formI, .present, .she, .feminine, .singular, .thirdPerson, .masculine, .singular,
                    FeedbackFact(.doerPerson, arabic: "مُخَاطَب", english: "2nd")]), doerRowName: .pronoun)
        #expect(facts.pronounParts == [
            AnswerSheetPronounParts(gender: "feminine", number: "singular", person: "3rd"),
            AnswerSheetPronounParts(gender: "masculine", number: "singular", person: "2nd"),
        ])
        #expect(facts.grid == [AnswerSheetFact(label: "Tense", arabic: "مُضَارِع", english: "present")])
    }

    /// أَنَا has no gender of its own, so its parts name none.
    @Test func aPronounWithNoGenderNamesNone() {
        let facts = QuizModel.answerSheetFacts(of: feedback(
            facts: [.formI, .present, FeedbackFact(.doer, arabic: "أَنَا", english: "I"), .singular, .firstPerson]),
            doerRowName: .pronoun)
        #expect(facts.pronounParts == [AnswerSheetPronounParts(gender: nil, number: "singular", person: "1st person")])
    }

    /// An answer saved before the root was shown has no root.
    @Test func anAnswerSavedBeforeRootsWereShownHasNoRoot() {
        let facts = QuizModel.answerSheetFacts(of: feedback(facts: [.formI, .present, .maruf, .marfu, .she]),
                                               doerRowName: .pronoun)
        #expect(facts.source == .sample(verb: "نَصَرَ يَنْصُرُ", note: "Form I"))
    }

    /// An answer saved before the pronoun's parts were kept has none, and names its
    /// pronoun in the grid, under the doer row's name.
    @Test func anAnswerSavedBeforeThePartsWereKeptNamesItsPronounInTheGrid() {
        let facts = QuizModel.answerSheetFacts(of: feedback(facts: [.formI, .she]), doerRowName: .subject)
        #expect(facts.pronounParts.isEmpty)
        #expect(facts.grid == [AnswerSheetFact(label: "Subject", arabic: "هِيَ", english: "she")])
    }

    /// A meaning is named Meaning, and keeps its Arabic absent.
    @Test func aMeaningIsNamedAndHasNoArabic() {
        let facts = QuizModel.answerSheetFacts(of: feedback(facts: [.formI, .meaning("to help")]), doerRowName: .pronoun)
        #expect(facts.grid == [AnswerSheetFact(label: "Meaning", arabic: nil, english: "to help")])
        #expect(facts.notes.isEmpty)
    }

    /// Facts with no form give a verb with no note; a derived noun has no pronoun, and its kind has no name.
    @Test func noFormMeansNoNoteUnderTheVerb() {
        let facts = QuizModel.answerSheetFacts(of: feedback(facts: [.ismFail]), doerRowName: .pronoun)
        #expect(facts.source == .sample(verb: "نَصَرَ يَنْصُرُ"))
        #expect(facts.pronounParts.isEmpty)
        #expect(facts.grid == [AnswerSheetFact(label: nil, arabic: "اسْم فَاعِل", english: "doer noun")])
    }
}
