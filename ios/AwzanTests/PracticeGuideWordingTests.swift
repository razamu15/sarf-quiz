// The Practice tour's steps: seven for a chart quiz with the ?, the derived nouns card as one step, no ? step while the ? is off, and the box in the middle first.

import SarfQuiz
import Testing
@testable import Awzan

@Suite("The Practice tour's steps")
struct PracticeGuideWordingTests {
    private func draft(_ quizType: QuizType) -> PlanDraft {
        var draft = PlanDraft.firstOpen(length: .fixed(15))
        draft.quizType = quizType
        return draft
    }

    private func places(_ quizType: QuizType, infoButtonShown: Bool) -> [PracticeGuidePlace] {
        PracticeGuideWording.steps(for: draft(quizType), infoButtonShown: infoButtonShown).map(\.place)
    }

    @Test(arguments: [QuizType.identify, .produce, .fromMeaning])
    func aChartQuizWithTheInfoButtonHasSeven(_ quizType: QuizType) {
        #expect(places(quizType, infoButtonShown: true) == [
            .middle, .pointsAt(.card(.quizType)), .pointsAt(.card(.verbs)), .pointsAt(.card(.charts)),
            .opens(.charts), .pointsAt(.infoButton), .pointsAt(.lengthAndStart),
        ])
    }

    @Test func derivedNounsHaveOneStepForTheirCard() {
        #expect(places(.derived, infoButtonShown: true) == [
            .middle, .pointsAt(.card(.quizType)), .pointsAt(.card(.verbs)), .pointsAt(.card(.charts)),
            .pointsAt(.infoButton), .pointsAt(.lengthAndStart),
        ])
        let card = PracticeGuideWording.steps(for: draft(.derived), infoButtonShown: true)[3]
        #expect(card.title == "Which derived nouns")
    }

    @Test func noInfoButtonNoInfoStep() {
        #expect(!places(.identify, infoButtonShown: false).contains(.pointsAt(.infoButton)))
        #expect(places(.identify, infoButtonShown: false).count == 6)
        #expect(places(.derived, infoButtonShown: false).count == 5)
    }

    @Test func theWords() {
        let steps = PracticeGuideWording.steps(for: draft(.identify), infoButtonShown: true)
        #expect(steps.map(\.title) == [
            "Build your own quiz", "What kind of question", "Which verbs", "Which charts",
            "Tick more for a wider mix", "What this setup asks", "Then press start",
        ])
        #expect(steps.allSatisfy { !$0.line.isEmpty })
    }

    /// Short cards: the charts card has no opened step, with nothing to tick on it, and both say what they hold.
    @Test func shortCardsSayWhatTheyHold() {
        let steps = PracticeGuideWording.steps(for: draft(.identify), infoButtonShown: true, shortCards: [.verbs, .charts])
        #expect(steps.map(\.place) == [
            .middle, .pointsAt(.card(.quizType)), .pointsAt(.card(.verbs)), .pointsAt(.card(.charts)),
            .pointsAt(.infoButton), .pointsAt(.lengthAndStart),
        ])
        #expect(steps[2].line == "These are the verbs you've covered. When you've been taught more, add them here.")
        #expect(steps[3].line == "This is the table you've covered. When you've been taught the next one, add it here.")
    }
}
