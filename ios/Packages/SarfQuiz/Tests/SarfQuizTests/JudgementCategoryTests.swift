// Which kind of question each judgement category's verdict comes from.

import Testing
@testable import SarfQuiz

@Suite("Judgement categories")
struct JudgementCategoryTests {
    /// Every parse row's verdict comes from the parse card.
    @Test(arguments: ParseAxis.allCases)
    func aParseRowComesFromTheParseCard(_ axis: ParseAxis) {
        #expect(JudgementCategory(axis).questionCategory == .parse)
    }

    /// Every other kind of question is its own category, and comes back as itself.
    @Test(arguments: QuestionCategory.allCases)
    func aWholeQuestionComesFromItsOwnKind(_ questionCategory: QuestionCategory) {
        guard let judgementCategory = JudgementCategory(questionCategory) else {
            #expect(questionCategory == .parse)
            return
        }
        #expect(judgementCategory.questionCategory == questionCategory)
    }
}
