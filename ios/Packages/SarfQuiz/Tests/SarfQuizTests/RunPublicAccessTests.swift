// What the app reads and makes of a run, through a plain import: a read or an init made internal stops this building.

import Foundation
import SarfQuiz   // not @testable: this file sees SarfQuiz as the app does
import Testing

@Suite("What the app sees of a run") @MainActor
struct RunPublicAccessTests {
    /// The app reads every field of a run, and everything read off them. The run is made in a file that can
    /// name its source; this one can't.
    @Test func theAppReadsARun() throws {
        let questions = [try QuestionSamples.parseCard(), try QuestionSamples.produce()]
        let answers = [try QuizRunSamples.doerMissed(), try QuizRunSamples.typedRight()]
        let run = try QuizRunSamples.handMadeRun(questions: questions, currentIndex: 1, answers: answers)
        #expect(run.sessionKind == .custom)
        #expect(run.pool.plan == QuizRunSamples.firstOpenPlan)
        #expect(run.questions == questions)
        #expect(run.currentIndex == 1)
        #expect(run.submission == .parse(picked: [:]))
        #expect(run.answers == answers)
        #expect(run.endedAt == nil)
        #expect(run.plan == QuizRunSamples.firstOpenPlan)
        #expect(run.currentQuestion == questions[1])
        #expect(run.currentAnswer == answers[1])
        #expect(!run.isEndless)
        #expect(run.total == 2)
        #expect(!run.hasNext)
        #expect(run.droppedForSession.isEmpty)
    }

    /// The app reads a score's three numbers: the quiz bar's ✓ and ✕, and Results' score.
    @Test func theAppReadsAScore() throws {
        let run = try QuizRunSamples.handMadeRun(questions: [try QuestionSamples.parseCard()],
                                                 answers: [try QuizRunSamples.doerMissed()])
        #expect(run.score.correct == 0)
        #expect(run.score.answered == 1)
        #expect(run.score.wrong == 1)
    }

    /// A preview makes the recorder that keeps nothing, and a run tells it its three things.
    @Test func theAppMakesTheRecorderThatKeepsNothing() throws {
        let told: any SessionRecorder = NoHistoryRecorder()
        told.open(.custom, plan: QuizRunSamples.firstOpenPlan, startedAt: QuizRunSamples.nineThirty)
        told.record(try QuizRunSamples.typedRight())
        told.close(endedAt: QuizRunSamples.nineThirty)
    }
}
