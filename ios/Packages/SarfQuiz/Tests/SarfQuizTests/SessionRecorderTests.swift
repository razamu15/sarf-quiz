// What a run can tell a recorder, by name, and the recorder that keeps none of it.

import Foundation
import Testing
@testable import SarfQuiz

@Suite("Session recorders") @MainActor
struct SessionRecorderTests {
    /// A recorder is told three things, each by its own name, in the order a session has them.
    @Test func aRecorderIsToldThreeThings() throws {
        let recorder = RecorderKeepingALog()
        let told: any SessionRecorder = recorder
        told.open(.custom, plan: QuizRunSamples.firstOpenPlan, startedAt: QuizRunSamples.nineThirty)
        told.record(try QuizRunSamples.doerMissed())
        told.close(endedAt: QuizRunSamples.nineThirty)
        #expect(recorder.log == ["open custom", "record parse", "close"])
    }

    /// The recorder that keeps nothing takes all three, so a test or a preview can play a whole session.
    @Test func theRecorderThatKeepsNothingTakesAllThree() throws {
        let told: any SessionRecorder = NoHistoryRecorder()
        told.open(.endless, plan: QuizRunSamples.endlessPlan, startedAt: QuizRunSamples.nineThirty)
        told.record(try QuizRunSamples.typedRight())
        told.close(endedAt: QuizRunSamples.nineThirty)
    }
}
