// The run starter's two starts: each hands its run a new recorder, the random source and the clock, and a pool that gives nothing starts nothing.

import Foundation
import Testing
@testable import SarfQuiz

/// The recorders a starter has made, in order.
///
/// Used by: QuizRunStarterStartTests.
@MainActor
private final class RecordersMade {
    var recorders: [RecorderKeepingALog] = []

    /// A starter that keeps each recorder it makes here; seed 7, 09:30.
    var starter: QuizRunStarter {
        QuizRunStarter(makeRecorder: { [self] in
            let recorder = RecorderKeepingALog()
            recorders.append(recorder)
            return recorder
        }, random: SeededRandomSource(seed: 7), now: { QuizCoverSamples.nineThirty })
    }
}

@Suite("The run starter's starts") @MainActor
struct QuizRunStarterStartTests {
    /// A drawn start: a run of the kind asked, with a recorder of its own that has heard it open, and
    /// the starter's clock.
    @Test func aDrawnRunGetsItsOwnRecorderAndTheClock() throws {
        let made = RecordersMade()
        let pool = try RunPools.walked(QuizCoverSamples.firstOpenPlan)
        let run = try #require(made.starter.start(drawingFrom: pool, as: .custom))
        #expect(made.recorders.count == 1)
        #expect(run.recorder as? RecorderKeepingALog === made.recorders.first)
        #expect(made.recorders.first?.log == ["open custom"])
        #expect(made.recorders.first?.datesTold == [QuizCoverSamples.nineThirty])
        #expect(run.sessionKind == .custom)
        #expect(run.questions.count == 10)
    }

    /// Two starts, two recorders: no run saves through another's.
    @Test func eachRunGetsANewRecorder() throws {
        let made = RecordersMade()
        let starter = made.starter
        let pool = try RunPools.walked(QuizCoverSamples.firstOpenPlan)
        let first = try #require(starter.start(drawingFrom: pool, as: .custom))
        let second = try #require(starter.start(drawingFrom: pool, as: .replay))
        #expect(made.recorders.count == 2)
        #expect(first.recorder as? RecorderKeepingALog !== second.recorder as? RecorderKeepingALog)
    }

    /// The starter keeps one seeded source and hands each run a copy, so two runs of a test draw alike.
    @Test func eachRunDrawsFromTheStartersSource() throws {
        let starter = RecordersMade().starter
        let pool = try RunPools.walked(QuizCoverSamples.firstOpenPlan)
        let first = try #require(starter.start(drawingFrom: pool, as: .custom))
        let second = try #require(starter.start(drawingFrom: pool, as: .custom))
        #expect(first.questions == second.questions)
    }

    /// A pool that gives no question: nil.
    @Test func aPoolThatGivesNothingStartsNothing() throws {
        let made = RecordersMade()
        #expect(made.starter.start(drawingFrom: try RunPools.empty(.identify, length: .fixed(5)), as: .custom) == nil)
    }

    /// Drill these again's start: exactly the questions given, as drillTheMisses, with a recorder of its own.
    @Test func anAskingRunAsksTheQuestionsGiven() throws {
        let made = RecordersMade()
        let pool = try RunPools.walked(QuizCoverSamples.firstOpenPlan)
        let questions = [try QuestionSamples.parseCard()]
        let run = made.starter.start(asking: questions, from: pool)
        #expect(run.questions == questions)
        #expect(run.sessionKind == .drillTheMisses)
        #expect(made.recorders.first?.log == ["open drillTheMisses"])
    }
}
