// A run made by hand keeps every field it was made with, and what the screens read is read off them.

import Foundation
import Testing
@testable import SarfQuiz

/// A run made by hand: its first question on screen, nothing picked yet, nothing
/// answered unless `answers` says so.
///
/// Used by: the tests below.
@MainActor
private func handMadeRun(source: QuestionSource, plan: QuizPlan = QuizRunSamples.firstOpenPlan, questions: [Question],
                 currentIndex: Int = 0, answers: [Answer] = [],
                 recorder: any SessionRecorder = NoHistoryRecorder()) throws -> QuizRun {
    QuizRun(
        sessionKind: .custom, pool: try QuizRunSamples.pool(plan), source: source, questions: questions,
        currentIndex: currentIndex, submission: .parse(picked: [:]), answers: answers, endedAt: nil,
        recorder: recorder, now: { QuizRunSamples.nineThirty })
}

@Suite("Quiz runs") @MainActor
struct QuizRunTests {
    /// Every stored field, read back by name: a rename stops the tests building.
    @Test func aRunKeepsWhatItWasMadeWith() throws {
        let questions = [try QuestionSamples.parseCard(), try QuestionSamples.produce()]
        let answer = try QuizRunSamples.doerMissed()
        let run = QuizRun(
            sessionKind: .preset(.salim), pool: try QuizRunSamples.pool(QuizRunSamples.firstOpenPlan),
            source: .drawnAtStart(droppedForSession: [.voice]), questions: questions,
            currentIndex: 1, submission: .typed(text: "يَنْصُرُ"), answers: [answer],
            endedAt: QuizRunSamples.nineThirty, recorder: NoHistoryRecorder(), now: { QuizRunSamples.nineThirty })
        #expect(run.sessionKind == .preset(.salim))
        #expect(run.pool.plan == QuizRunSamples.firstOpenPlan)
        #expect(run.questions == questions)
        #expect(run.currentIndex == 1)
        #expect(run.submission == .typed(text: "يَنْصُرُ"))
        #expect(run.answers == [answer])
        #expect(run.endedAt == QuizRunSamples.nineThirty)
        guard case .drawnAtStart(let dropped) = run.source else {
            Issue.record("the run lost its source")
            return
        }
        #expect(dropped == [.voice])
    }

    /// What an intent changes can be set from another file of SarfQuiz, where the starts and intents live:
    /// a setter turned private stops this building.
    @Test func anotherFileOfTheModuleCanSetWhatAnIntentChanges() throws {
        let run = try handMadeRun(source: .given, questions: [try QuestionSamples.parseCard()])
        let typed = try QuestionSamples.produce()
        let missed = try QuizRunSamples.doerMissed()
        run.source = .drawnAtStart(droppedForSession: [.voice])
        run.questions.append(typed)
        run.answers.append(missed)
        run.currentIndex = 1
        run.submission = .typed(text: "يَنْصُرَ")
        run.endedAt = QuizRunSamples.nineThirty
        #expect(run.droppedForSession == [.voice])
        #expect(run.currentQuestion == typed)
        #expect(run.answers == [missed])
        #expect(run.submission == .typed(text: "يَنْصُرَ"))
        #expect(run.endedAt == QuizRunSamples.nineThirty)
    }

    /// The run tells the recorder it was given, and reads its dates from the clock it was given.
    @Test func aRunKeepsItsRecorderAndItsClock() throws {
        let recorder = RecorderKeepingALog()
        let run = try handMadeRun(source: .given, questions: [try QuestionSamples.parseCard()],
                                         recorder: recorder)
        #expect((run.recorder as? RecorderKeepingALog) === recorder)
        #expect(run.now() == QuizRunSamples.nineThirty)
    }

    /// The plan is read off the pool, never kept beside it.
    @Test func itsPlanIsItsPools() throws {
        let run = try handMadeRun(source: .given, questions: [try QuestionSamples.parseCard()])
        #expect(run.plan == run.pool.plan)
        #expect(run.plan == QuizRunSamples.firstOpenPlan)
    }

    /// The question on screen is the one at the run's index.
    @Test func theQuestionOnScreenIsTheOneAtItsIndex() throws {
        let questions = [try QuestionSamples.parseCard(), try QuestionSamples.produce()]
        let run = try handMadeRun(source: .drawnAtStart(droppedForSession: []), questions: questions,
                                         currentIndex: 1, answers: [try QuizRunSamples.doerMissed()])
        #expect(run.currentQuestion == questions[1])
    }

    /// A question not yet checked has no answer; once checked, its answer is the one at its index.
    @Test func aQuestionHasAnAnswerOnlyOnceChecked() throws {
        let questions = [try QuestionSamples.parseCard(), try QuestionSamples.produce()]
        let missed = try QuizRunSamples.doerMissed()
        let onTheSheet = try handMadeRun(source: .drawnAtStart(droppedForSession: []),
                                                questions: questions, answers: [missed])
        let onTheNext = try handMadeRun(source: .drawnAtStart(droppedForSession: []),
                                               questions: questions, currentIndex: 1, answers: [missed])
        #expect(onTheSheet.currentAnswer == missed)
        #expect(onTheNext.currentAnswer == nil)
    }

    /// A run drawn at the start, or given its questions, has a set length: its questions.
    @Test func aRunOfASetLengthHasATotal() throws {
        let questions = [try QuestionSamples.parseCard(), try QuestionSamples.produce()]
        for source in [QuestionSource.drawnAtStart(droppedForSession: []), .given] {
            let run = try handMadeRun(source: source, questions: questions)
            #expect(!run.isEndless)
            #expect(run.total == 2)
        }
    }

    /// An endless run has no total: not a large number, none.
    @Test func anEndlessRunHasNoTotal() throws {
        let stream = QuestionStream(droppedForSession: [], recentQuestions: [], random: SteppingRandomSource())
        let run = try handMadeRun(source: .drawnOneAtATime(stream), plan: QuizRunSamples.endlessPlan,
                                         questions: [try QuestionSamples.parseCard()])
        #expect(run.isEndless)
        #expect(run.total == nil)
    }

    /// Another question follows until the last one is on screen.
    @Test func anotherQuestionFollowsUntilTheLast() throws {
        let questions = [try QuestionSamples.parseCard(), try QuestionSamples.produce()]
        let missed = try QuizRunSamples.doerMissed()
        #expect(try handMadeRun(source: .given, questions: questions, answers: [missed]).hasNext)
        #expect(try !handMadeRun(source: .given, questions: questions, currentIndex: 1,
                                        answers: [missed, try QuizRunSamples.typedRight()]).hasNext)
    }

    /// The score counts words: a parse card with one row wrong is one word wrong.
    @Test func theScoreCountsWords() throws {
        let questions = [try QuestionSamples.parseCard(), try QuestionSamples.produce()]
        let run = try handMadeRun(source: .given, questions: questions, currentIndex: 1,
                                         answers: [try QuizRunSamples.doerMissed(), try QuizRunSamples.typedRight()])
        #expect(run.score == QuizScore(correct: 1, answered: 2))
    }

    /// The rows the session stopped asking come from where its questions came from; a given run drops none.
    @Test func theRowsDroppedAreTheSourcesOwn() throws {
        let card = [try QuestionSamples.parseCard()]
        let atStart = try handMadeRun(source: .drawnAtStart(droppedForSession: [.voice]), questions: card)
        let stream = QuestionStream(droppedForSession: [.doer], recentQuestions: [], random: SteppingRandomSource())
        let endless = try handMadeRun(source: .drawnOneAtATime(stream), plan: QuizRunSamples.endlessPlan,
                                             questions: card)
        let given = try handMadeRun(source: .given, questions: card)
        #expect(atStart.droppedForSession == [.voice])
        #expect(endless.droppedForSession == [.doer])
        #expect(given.droppedForSession.isEmpty)
    }
}
