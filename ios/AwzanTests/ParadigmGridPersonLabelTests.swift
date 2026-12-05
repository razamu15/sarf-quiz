// A person's label on the paradigm grid: the lines each label language draws, and the wording the quiz gives each person and gender.

import Testing
@testable import Awzan

struct ParadigmGridPersonLabelTests {
    private let label = ParadigmGridPersonLabel(arabic: "غَائِب", english: "3rd")

    /// Arabic over English, as the column heads are.
    @Test func bothLanguagesAreArabicOverEnglish() {
        #expect(label.lines(in: .arabicOverEnglish) == [.arabic("غَائِب"), .english("3rd")])
    }

    @Test func englishAloneIsOneLine() {
        #expect(label.lines(in: .english) == [.english("3rd")])
    }

    @Test func arabicAloneIsOneLine() {
        #expect(label.lines(in: .arabic) == [.arabic("غَائِب")])
    }

    // MARK: The quiz's wording

    @Test func theQuizNamesEachPerson() {
        let heads = QuizCopy.peekRowHeads
        #expect(heads.personLabel(for: .third) == ParadigmGridPersonLabel(arabic: "غَائِب", english: "3rd"))
        #expect(heads.personLabel(for: .second) == ParadigmGridPersonLabel(arabic: "مُخَاطَب", english: "2nd"))
        #expect(heads.personLabel(for: .first) == ParadigmGridPersonLabel(arabic: "مُتَكَلِّم", english: "1st"))
    }

    /// The marks are English, and VoiceOver says the whole word.
    @Test func theQuizMarksEachGenderInEnglish() {
        let heads = QuizCopy.peekRowHeads
        #expect(heads.genderLabel(for: .masculine) == ParadigmGridGenderLabel(mark: "m", spoken: "masculine"))
        #expect(heads.genderLabel(for: .feminine) == ParadigmGridGenderLabel(mark: "f", spoken: "feminine"))
    }
}
