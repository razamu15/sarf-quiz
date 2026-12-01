// Which quiz types ask about words that sit in conjugation charts: every type but Derived nouns.

import SarfQuiz
import Testing

@Suite("Quiz types and charts")
struct QuizTypeChartsTests {
    /// Parse, write and meaning questions are about chart cells; a derived noun sits in no chart.
    @Test(arguments: [
        (QuizType.identify, true),
        (.produce, true),
        (.derived, false),
        (.fromMeaning, true),
    ])
    func everyTypeButDerivedNounsSitsInCharts(quizType: QuizType, sitsInCharts: Bool) {
        #expect(quizType.wordsSitInCharts == sitsInCharts)
    }

    /// Practice's chart scope reads the same rule, for every type.
    @Test(arguments: QuizType.allCases)
    func practicesChartScopeReadsTheSameRule(quizType: QuizType) {
        var draft = PlanDraft.firstOpen(length: .fixed(10))
        draft.quizType = quizType
        #expect(draft.chartAxesApply == quizType.wordsSitInCharts)
    }
}
