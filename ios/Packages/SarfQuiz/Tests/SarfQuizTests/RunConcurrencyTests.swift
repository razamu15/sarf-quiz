// Where the run's types may live: the run is observed on the main actor, so is every recorder, and the rest can go to another thread.

import Observation
import Testing
@testable import SarfQuiz

// FUTURE FIX, one requireSendable: SendableTests and RandomSourceTests keep
// their own private copies. Make one internal and drop the other two, in one
// change to the three files.
/// Compiles only for a Sendable type, so a type that stops being one stops the
/// tests building.
///
/// Used by: the tests below.
private func requireSendable<Value: Sendable>(_: Value.Type) {}

/// Compiles only for an observed type, so a type that stops being one stops the
/// tests building.
///
/// Used by: aRunIsObserved below.
private func requireObservable<Value: Observable>(_: Value.Type) {}

@Suite("The run's actor and threads")
struct RunConcurrencyTests {
    /// The run is Observable, so a view can watch it. That each field an intent
    /// changes tells the view is checked in QuizRunObservationTests.
    @Test func aRunIsObserved() {
        requireObservable(QuizRun.self)
    }

    /// The run lives on the main actor. A class on it is Sendable; the same
    /// class with its vars and no actor is not.
    @Test func aRunIsOnTheMainActor() {
        requireSendable(QuizRun.self)
    }

    /// A class that conforms to SessionRecorder takes the main actor from it,
    /// and is Sendable only through that.
    @Test func aRecorderIsOnTheMainActor() {
        requireSendable(RecorderKeepingALog.self)
    }

    /// What drawing holds is values only, so the drawing could leave the main
    /// thread with the pool, and a score can come back from where it was counted.
    @Test func whatDrawingHoldsCanGoToAnotherThread() {
        requireSendable(QuestionSource.self)
        requireSendable(QuestionStream.self)
        requireSendable(RecentQuestion.self)
        requireSendable(QuizScore.self)
    }
}
