// When a callout shows and when the guide is over: one step at a time at its own stage, the two checked steps in turn on one question, Next and Skip at every step, Continue passing the question's checked steps, and never again once ended, skipped or held back.

import Foundation
import SarfQuiz
import SwiftData
import Testing
@testable import Awzan

@MainActor
@Suite("The quiz callouts as they go")
struct QuizGuideTests {
    private let store = GuidesSeenStoreInMemory()
    private let seen: GuidesSeen

    init() {
        seen = GuidesSeen(store: store)
    }

    private func breakDownGuide() throws -> QuizGuide {
        try #require(QuizGuide.starting(for: .identify, seen: seen, inThisLaunch: .shownUntilSeen))
    }

    /// What a shown step points at, and which step it is of how many.
    private struct Shown: Equatable {
        let target: QuizGuideTarget
        let number: Int
        let count: Int

        init(_ target: QuizGuideTarget, _ number: Int, _ count: Int) {
            self.target = target
            self.number = number
            self.count = count
        }
    }

    private func shown(_ guide: QuizGuide, at stage: QuizGuideStage) -> Shown? {
        guide.shownStep(at: stage).map { Shown($0.callout.target, $0.number, $0.count) }
    }

    // MARK: Whether there is a guide

    @Test func onlyTypesWithCalloutsNeverEndedInAShowingLaunchGetOne() {
        #expect(QuizGuide.starting(for: .identify, seen: seen, inThisLaunch: .shownUntilSeen) != nil)
        #expect(QuizGuide.starting(for: .produce, seen: seen, inThisLaunch: .shownUntilSeen) != nil)
        #expect(QuizGuide.starting(for: .derived, seen: seen, inThisLaunch: .shownUntilSeen) == nil)
        #expect(QuizGuide.starting(for: .fromMeaning, seen: seen, inThisLaunch: .shownUntilSeen) == nil)
        #expect(QuizGuide.starting(for: .identify, seen: seen, inThisLaunch: .heldBack) == nil)
        seen.endQuizGuide(for: .identify, .skipped)
        #expect(QuizGuide.starting(for: .identify, seen: seen, inThisLaunch: .shownUntilSeen) == nil)
        #expect(QuizGuide.starting(for: .produce, seen: seen, inThisLaunch: .shownUntilSeen) != nil)
    }

    // MARK: The steps in turn

    /// Next walks the steps; the Check step's Next leaves nothing until Check, then the
    /// two checked steps show in turn on the same question, and the last one's Done ends
    /// the guide as finished, saved.
    @Test func nextWalksEveryStepToTheEnd() throws {
        let guide = try breakDownGuide()
        #expect(shown(guide, at: .asked) == Shown(.firstParseRow, 1, 4))
        guide.next(at: .asked)
        #expect(shown(guide, at: .asked) == Shown(.checkButton, 2, 4))
        guide.next(at: .asked)
        #expect(shown(guide, at: .asked) == nil)
        #expect(shown(guide, at: .checkedMissedWithWhyButtons) == Shown(.firstWhyRow, 3, 4))
        #expect(guide.shownStep(at: .checkedRight)?.isLast == false)
        guide.next(at: .checkedMissedWithWhyButtons)
        #expect(shown(guide, at: .checkedMissedWithWhyButtons) == Shown(.answerSheet, 4, 4))
        #expect(guide.shownStep(at: .checkedMissedWithWhyButtons)?.isLast == true)
        #expect(guide.ending == nil)
        guide.next(at: .checkedMissedWithWhyButtons)
        #expect(guide.ending == .finished)
        #expect(seen.quizGuideEnding(for: .identify) == .finished)
        #expect(shown(guide, at: .asked) == nil)
        #expect(shown(guide, at: .checkedRight) == nil)
    }

    /// Checked before the asked steps were passed: the checked step shows at once.
    @Test func checkingEarlyGoesStraightToTheCheckedStep() throws {
        let guide = try breakDownGuide()
        #expect(shown(guide, at: .checkedMissed) == Shown(.answerSheet, 3, 4))
        guide.next(at: .checkedMissed)
        #expect(shown(guide, at: .checkedMissed) == Shown(.answerSheet, 4, 4))
        guide.next(at: .checkedMissed)
        #expect(guide.ending == .finished)
    }

    /// Write the word walks its four steps the same way, the last two on the checked question.
    @Test func writeTheWordWalksItsFourSteps() throws {
        let guide = try #require(QuizGuide.starting(for: .produce, seen: seen, inThisLaunch: .shownUntilSeen))
        #expect(shown(guide, at: .asked) == Shown(.promptCard, 1, 4))
        guide.next(at: .asked)
        #expect(shown(guide, at: .asked) == Shown(.typedField, 2, 4))
        guide.next(at: .asked)
        #expect(shown(guide, at: .checkedMissed) == Shown(.answerSheet, 3, 4))
        guide.next(at: .checkedMissed)
        #expect(shown(guide, at: .checkedMissed) == Shown(.answerSheet, 4, 4))
        guide.next(at: .checkedMissed)
        #expect(seen.quizGuideEnding(for: .produce) == .finished)
    }

    /// Skip at any step ends the guide for good, saved as skipped.
    @Test(arguments: [0, 1, 2, 3])
    func skipEndsItAtEveryStep(_ nextsFirst: Int) throws {
        let guide = try breakDownGuide()
        for _ in 0..<min(nextsFirst, 2) { guide.next(at: .asked) }
        let stage: QuizGuideStage = nextsFirst >= 2 ? .checkedRight : .asked
        if nextsFirst == 3 { guide.next(at: .checkedRight) }
        #expect(guide.shownStep(at: stage)?.number == nextsFirst + 1)
        guide.skip()
        #expect(guide.ending == .skipped)
        #expect(seen.quizGuideEnding(for: .identify) == .skipped)
        #expect(guide.shownStep(at: .asked) == nil)
        #expect(guide.shownStep(at: .checkedRight) == nil)
        #expect(QuizGuide.starting(for: .identify, seen: GuidesSeen(store: store), inThisLaunch: .shownUntilSeen) == nil)
    }

    /// Continue on a checked question while step 3 shows passes step 3 and step 4,
    /// which belongs to the same question, so the next answer shows no callout; leaving
    /// a question still asked passes nothing.
    @Test func continueOnStepThreePassesStepFourToo() throws {
        let guide = try breakDownGuide()
        guide.questionLeft(at: .asked)
        #expect(guide.shownStep(at: .asked)?.number == 1)
        #expect(guide.shownStep(at: .checkedRight)?.number == 3)
        guide.questionLeft(at: .checkedRight)
        #expect(guide.ending == .finished)
        #expect(seen.quizGuideEnding(for: .identify) == .finished)
        #expect(guide.shownStep(at: .checkedMissed) == nil)
    }

    /// Continue while step 4 shows ends the guide as finished.
    @Test func continueOnStepFourFinishes() throws {
        let guide = try breakDownGuide()
        guide.next(at: .checkedMissed)
        #expect(guide.shownStep(at: .checkedMissed)?.number == 4)
        guide.questionLeft(at: .checkedMissed)
        #expect(guide.ending == .finished)
        #expect(seen.quizGuideEnding(for: .identify) == .finished)
    }

    /// Quitting halfway saves nothing: the next quiz of the type starts the guide again.
    @Test func quittingHalfwaySavesNothing() throws {
        let guide = try breakDownGuide()
        guide.next(at: .asked)
        #expect(store.names.isEmpty)
        #expect(QuizGuide.starting(for: .identify, seen: seen, inThisLaunch: .shownUntilSeen) != nil)
    }

    // MARK: The stage

    /// A real Break down the word question: asked until checked, then how it went.
    @Test func theStageFollowsTheQuestion() throws {
        let storageName = "QuizGuideTests-\(UUID().uuidString)"
        defer { UserDefaults.standard.removePersistentDomain(forName: storageName) }
        let app = try AppModel.load(settings: Settings(defaults: try #require(UserDefaults(suiteName: storageName))),
                                    historyStore: ModelConfiguration(isStoredInMemoryOnly: true),
                                    guidesSeenStore: GuidesSeenStoreInMemory())
        var draft = app.practice.draft
        draft.quizType = .identify
        let pool = WordPool(plan: draft.plan(playableTypes: app.playableTypes, covered: nil), lexicon: app.lexicon,
                            conjugation: app.conjugation)
        #expect(app.openQuiz(drawingFrom: pool, as: .custom) == .opened)
        let quiz = QuizModel(run: try #require(app.quizCover?.run), doerRowName: .pronoun)
        #expect(quiz.guideStage(hasWhyButtons: true) == .asked)
        guard case .parse(let rows) = quiz.answerArea else { Issue.record("not a parse card"); return }
        // Each row's first chip, right or wrong: the stage says which.
        for row in rows {
            quiz.tapChip(try #require(row.chips.first).key, in: row.axis)
        }
        quiz.check()
        let isCorrect = try #require(quiz.answerSheet?.isCorrect)
        #expect(quiz.guideStage(hasWhyButtons: true) == (isCorrect ? .checkedRight : .checkedMissedWithWhyButtons))
        #expect(quiz.guideStage(hasWhyButtons: false) == (isCorrect ? .checkedRight : .checkedMissed))
    }
}
