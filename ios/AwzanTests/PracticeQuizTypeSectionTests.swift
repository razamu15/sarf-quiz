// The question card's rows: four, in the quiz types' order, the draft's one chosen, each choosing its own type.

import SarfQuiz
import Testing
@testable import Awzan

@MainActor
struct PracticeQuizTypeSectionTests {
    @Test func fourRowsInTheQuizTypesOrder() {
        let rows = PracticeQuizTypeSection.rows(.firstOpen(length: .fixed(15))) { _ in }
        #expect(rows.map(\.name) == ["Break down the word", "Write the word", "Derived nouns", "Match the meaning"])
    }

    /// Each row says its own type's name, Arabic and line, from the glossary.
    @Test func eachRowSaysItsOwnType() {
        let cards = PracticeQuizTypeSection.rows(.firstOpen(length: .fixed(15))) { _ in }
        #expect(cards.map(\.name) == QuizType.allCases.map(\.term.english))
        #expect(cards.map(\.arabic) == QuizType.allCases.map(\.term.arabic))
        #expect(cards.map(\.summary) == QuizType.allCases.map(\.summary))
        #expect(cards[2].arabic == "المُشْتَقَّات")
        #expect(cards[3].summary == "You read an English meaning — choose the Arabic word that says it.")
    }

    @Test(arguments: QuizType.allCases)
    func onlyTheDraftsTypeIsChosen(_ quizType: QuizType) {
        var draft = PlanDraft.firstOpen(length: .fixed(10))
        draft.quizType = quizType
        let cards = PracticeQuizTypeSection.rows(draft) { _ in }
        #expect(cards.map(\.isSelected) == QuizType.allCases.map { $0 == quizType })
    }

    @Test func eachCardChoosesItsOwnType() {
        let chosen = TapRecorder<QuizType>()
        let cards = PracticeQuizTypeSection.rows(.firstOpen(length: .fixed(15)), choose: chosen.record)
        for card in cards { card.action() }
        #expect(chosen.values == [.identify, .produce, .derived, .fromMeaning])
    }
}
