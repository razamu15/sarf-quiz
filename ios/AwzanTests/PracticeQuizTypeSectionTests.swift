// The quiz-type cards: four, two to a row, in the quiz types' order, the draft's one chosen, each choosing its own type.

import SarfQuiz
import Testing
@testable import Awzan

@MainActor
struct PracticeQuizTypeSectionTests {
    @Test func fourCardsTwoToARowInTheQuizTypesOrder() {
        let rows = PracticeQuizTypeSection.rows(.firstOpen(length: .fixed(10))) { _ in }
        #expect(rows.map { $0.map(\.name) } == [
            ["Parse the word", "Write the word"],
            ["Derived nouns", "Match the meaning"],
        ])
    }

    /// Each card says its own type's name, Arabic and line, from the glossary.
    @Test func eachCardSaysItsOwnType() {
        let cards = PracticeQuizTypeSection.rows(.firstOpen(length: .fixed(10))) { _ in }.flatMap { $0 }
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
        let cards = PracticeQuizTypeSection.rows(draft) { _ in }.flatMap { $0 }
        #expect(cards.map(\.isSelected) == QuizType.allCases.map { $0 == quizType })
    }

    @Test func eachCardChoosesItsOwnType() {
        let chosen = TapRecorder<QuizType>()
        let cards = PracticeQuizTypeSection.rows(.firstOpen(length: .fixed(10)), choose: chosen.record).flatMap { $0 }
        for card in cards { card.action() }
        #expect(chosen.values == [.identify, .produce, .derived, .fromMeaning])
    }
}
