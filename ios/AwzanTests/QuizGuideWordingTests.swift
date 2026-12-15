// The callout table: every quiz type has an entry, Break down the word and Write the word have their four steps in order with their targets and words, and the two one-tap types have none.

import SarfQuiz
import Testing
@testable import Awzan

@Suite("The callouts of each quiz type")
struct QuizGuideWordingTests {
    /// Each step's target, at each stage, in order: what the student is shown, one row per step.
    private func targets(of quizType: QuizType) -> [[QuizGuideTarget?]] {
        guard case .callouts(let steps) = QuizGuideWording.plan(for: quizType) else { return [] }
        let stages: [QuizGuideStage] = [.asked, .checkedRight, .checkedMissed, .checkedMissedWithWhyButtons]
        return steps.map { step in stages.map { step.callout(at: $0)?.target } }
    }

    @Test func everyQuizTypeHasAnEntry() {
        for quizType in QuizType.allCases {
            switch QuizGuideWording.plan(for: quizType) {
            case .callouts(let steps): #expect(!steps.isEmpty, "\(quizType)")
            case .noCallouts:          break
            }
        }
    }

    @Test func breakDownTheWord() throws {
        #expect(targets(of: .identify) == [
            [.firstParseRow, nil, nil, nil],
            [.checkButton, nil, nil, nil],
            [nil, .answerSheet, .answerSheet, .firstWhyRow],
            [nil, .answerSheet, .answerSheet, .answerSheet],
        ])
        guard case .callouts(let steps) = QuizGuideWording.plan(for: .identify) else {
            Issue.record("Break down the word has callouts"); return
        }
        #expect(steps[0].callout(at: .asked)?.title == "Answer every row")
        #expect(steps[0].callout(at: .asked)?.line == "Each row is one fact about the word. Some take more than one answer.")
        #expect(steps[1].callout(at: .asked)?.title == "Then tap Check")
        #expect(steps[1].callout(at: .asked)?.line == "You can change your answers until you are ready.")
        #expect(steps[2].callout(at: .checkedRight)?.title == "Swipe up on the card for more details.")
        #expect(steps[2].callout(at: .checkedRight)?.line == "It shows the word's root letters and other facts.")
        #expect(steps[2].callout(at: .checkedMissed)?.title == "The card shows your mistakes")
        #expect(steps[2].callout(at: .checkedMissed)?.line == "Each incorrect answer has a tip inside.")
        #expect(steps[2].callout(at: .checkedMissedWithWhyButtons)?.title == "Tap Explain to see the mistake")
        #expect(steps[2].callout(at: .checkedMissedWithWhyButtons)?.line == "It lets you compare words side by side.")
        expectSwipeTheCardUp(steps[3])
    }

    /// A written word never has Explain buttons, so a miss gets the sheet either way.
    @Test func writeTheWord() throws {
        #expect(targets(of: .produce) == [
            [.promptCard, nil, nil, nil],
            [.typedField, nil, nil, nil],
            [nil, .answerSheet, .answerSheet, .answerSheet],
            [nil, .answerSheet, .answerSheet, .answerSheet],
        ])
        guard case .callouts(let steps) = QuizGuideWording.plan(for: .produce) else {
            Issue.record("Write the word has callouts"); return
        }
        #expect(steps[0].callout(at: .asked)?.title == "These facts describe one word")
        #expect(steps[0].callout(at: .asked)?.line == "Your answer must match all of them.")
        #expect(steps[1].callout(at: .asked)?.title == "Type it with every ḥaraka")
        #expect(steps[1].callout(at: .asked)?.line == "Then tap Check.")
        #expect(steps[2].callout(at: .checkedRight)?.title == "Swipe up on the card for more details.")
        #expect(steps[2].callout(at: .checkedMissed)?.title == "See where it went wrong")
        #expect(steps[2].callout(at: .checkedMissed)?.line == "The card marks the letters that differ.")
        expectSwipeTheCardUp(steps[3])
    }

    /// The answer card's own line is about to change, so no callout quotes it, and
    /// every callout calls it the card.
    @Test func noCalloutQuotesTheCardsLineOrSaysSheet() {
        for quizType in QuizType.allCases {
            guard case .callouts(let steps) = QuizGuideWording.plan(for: quizType) else { continue }
            let stages: [QuizGuideStage] = [.asked, .checkedRight, .checkedMissed, .checkedMissedWithWhyButtons]
            for callout in steps.flatMap({ step in stages.compactMap { step.callout(at: $0) } }) {
                let words = callout.title + " " + callout.line
                #expect(!words.contains("Drag up to see why"), "\(quizType): \(words)")
                #expect(!words.lowercased().contains("sheet"), "\(quizType): \(words)")
            }
        }
    }

    /// Both types' fourth step: the answer card, a line for a right answer and one for a miss.
    private func expectSwipeTheCardUp(_ step: QuizGuideStep) {
        #expect(step.callout(at: .asked) == nil)
        #expect(step.callout(at: .checkedRight)?.title == "Swipe up on the card for more details.")
        #expect(step.callout(at: .checkedRight)?.line == "It shows the word's root letters and other facts.")
        #expect(step.callout(at: .checkedMissed)?.title == "Swipe up on the card for more details.")
        #expect(step.callout(at: .checkedMissed)?.line
                == "It shows the word's root, its facts and a tip for what you missed.")
        #expect(step.callout(at: .checkedMissedWithWhyButtons) == step.callout(at: .checkedMissed))
    }

    @Test func theOneTapTypesHaveNone() {
        #expect(QuizGuideWording.plan(for: .derived) == .noCallouts(.oneTapAnswersIt))
        #expect(QuizGuideWording.plan(for: .fromMeaning) == .noCallouts(.oneTapAnswersIt))
    }

    @Test func theCardsWords() {
        #expect(QuizGuideWording.next == "Next")
        #expect(QuizGuideWording.done == "Done")
        #expect(QuizGuideWording.skip == "Skip")
        #expect(QuizGuideWording.stepCount(3, of: 4) == "3 of 4")
        #expect(QuizGuideWording.stepCount(4, of: 4) == "4 of 4")
    }
}
