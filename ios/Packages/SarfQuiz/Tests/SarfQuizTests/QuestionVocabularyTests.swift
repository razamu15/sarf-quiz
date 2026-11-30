// The saved ids of the question vocabulary, typed out, and how they map onto each other.

import Testing
@testable import SarfQuiz

@Suite("Question vocabulary")
struct QuestionVocabularyTests {
    @Test func theSixCategoriesSavedIds() {
        #expect(QuestionCategory.allCases.map(\.rawValue) ==
            ["parse", "derivedPick", "derivedKind", "derivedForm", "produce", "fromMeaning"])
    }

    @Test func eachCategoryBelongsToOneQuizType() {
        #expect(QuestionCategory.parse.quizType == .identify)
        #expect(QuestionCategory.derivedPick.quizType == .derived)
        #expect(QuestionCategory.derivedKind.quizType == .derived)
        #expect(QuestionCategory.derivedForm.quizType == .derived)
        #expect(QuestionCategory.produce.quizType == .produce)
        #expect(QuestionCategory.fromMeaning.quizType == .fromMeaning)
    }

    /// Every quiz type has at least one kind of question.
    @Test func everyQuizTypeIsAsked() {
        #expect(Set(QuestionCategory.allCases.map(\.quizType)) == Set(QuizType.allCases))
    }

    /// The case order is the card's order, top to bottom.
    @Test func theEightAxesSavedIdsInCardOrder() {
        #expect(ParseAxis.allCases.map(\.rawValue) == ["form", "tense", "mood", "voice", "doer",
                                                      "gender", "person", "number"])
    }

    @Test func theIrabRowsFourAnswers() {
        #expect(IrabState.allCases.map(\.rawValue) == ["raf", "nasb", "jazm", "mabni"])
    }

    @Test func theTwoSelectionRules() {
        #expect(SelectionRule.allCases.map(\.rawValue) == ["one", "many"])
    }

    @Test func theThirteenJudgementCategoriesSavedIds() {
        #expect(JudgementCategory.allCases.map(\.rawValue) == [
            "form", "tense", "mood", "voice", "doer", "gender", "person", "number",
            "derivedPick", "derivedKind", "derivedForm", "produce", "fromMeaning",
        ])
    }

    /// A parse row counts as its own axis, by the same id.
    @Test func aParseRowCountsAsItsAxis() {
        #expect(JudgementCategory(.form) == .form)
        #expect(JudgementCategory(.tense) == .tense)
        #expect(JudgementCategory(.mood) == .mood)
        #expect(JudgementCategory(.voice) == .voice)
        #expect(JudgementCategory(.doer) == .doer)
    }

    /// A whole question counts as its category; a parse card never does.
    @Test func aWholeQuestionCountsAsItsCategory() {
        #expect(JudgementCategory(QuestionCategory.parse) == nil)
        #expect(JudgementCategory(QuestionCategory.derivedPick) == .derivedPick)
        #expect(JudgementCategory(QuestionCategory.derivedKind) == .derivedKind)
        #expect(JudgementCategory(QuestionCategory.derivedForm) == .derivedForm)
        #expect(JudgementCategory(QuestionCategory.produce) == .produce)
        #expect(JudgementCategory(QuestionCategory.fromMeaning) == .fromMeaning)
    }

    /// A verdict is saved under its source's own id: the doer row's verdict is
    /// "doer", a which-derivative question's is "derivedKind".
    @Test func eachVerdictCategoryIsSavedAsItsSourcesId() {
        for axis in ParseAxis.allCases {
            #expect(JudgementCategory(axis).rawValue == axis.rawValue)
        }
        for category in QuestionCategory.allCases {
            guard let verdict = JudgementCategory(category) else { continue }
            #expect(verdict.rawValue == category.rawValue)
        }
    }

    /// One flat column holds both vocabularies, so an axis and a category may
    /// never share an id, and every verdict category comes from exactly one of them.
    @Test func theTwoVocabulariesShareNoIdAndCoverTheVerdicts() {
        let axes = Set(ParseAxis.allCases.map(\.rawValue))
        let categories = Set(QuestionCategory.allCases.map(\.rawValue))
        #expect(axes.isDisjoint(with: categories))

        let fromAxes = ParseAxis.allCases.map { JudgementCategory($0) }
        let fromCategories = QuestionCategory.allCases.compactMap { JudgementCategory($0) }
        #expect(fromAxes + fromCategories == JudgementCategory.allCases)
    }
}
