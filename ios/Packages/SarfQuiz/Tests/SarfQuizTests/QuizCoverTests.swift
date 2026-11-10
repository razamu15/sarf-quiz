// A new quiz cover shows the questions of the run it was given, keeps its starter, and is one showing, told apart by itself.

import Observation
import Testing
@testable import SarfQuiz

/// Counts the times a cover asked to be taken down.
///
/// Used by: the tests below.
@MainActor
private final class CoverCloses {
    var count = 0
}

/// Compiles only for an observed type, so a cover that stops being one stops the tests building.
///
/// Used by: aCoverIsObservedOnTheMainActor below.
private func requireObservable<Value: Observable>(_: Value.Type) {}

/// Compiles only for a Sendable type. A class is Sendable here only through its actor.
///
/// Used by: aCoverIsObservedOnTheMainActor below.
private func requireSendable<Value: Sendable>(_: Value.Type) {}

@Suite("The quiz cover") @MainActor
struct QuizCoverTests {
    /// A cover opens on the questions of the run it is given, and reads its run off the page.
    @Test func aNewCoverShowsTheQuizOfItsRun() throws {
        let run = try QuizCoverSamples.runGoingOn()
        let cover = QuizCover(run: run, starter: QuizCoverSamples.starterKeepingNothing(), closeCover: {})
        guard case .quiz(let shown) = cover.page else {
            Issue.record("a new cover does not show the quiz")
            return
        }
        #expect(shown === run)
        #expect(cover.run === run)
    }

    /// The tests' init opens a cover on the page it is given: here Results, of a run that has ended.
    @Test func aCoverMadeOnResultsShowsResults() throws {
        let ended = try QuizCoverSamples.runEnded()
        let cover = QuizCover(page: .results(ended), starter: QuizCoverSamples.starterKeepingNothing(),
                              closeCover: {})
        guard case .results(let shown) = cover.page else {
            Issue.record("a cover made on Results does not show Results")
            return
        }
        #expect(shown === ended)
        #expect(cover.run === ended)
    }

    /// The cover keeps the starter it was given, for the runs it starts after the first.
    @Test func aCoverKeepsItsStarter() throws {
        let cover = QuizCover(run: try QuizCoverSamples.runGoingOn(),
                              starter: QuizCoverSamples.starterKeepingNothing(), closeCover: {})
        #expect(cover.starter.now() == QuizCoverSamples.nineThirty)
        #expect(cover.starter.makeRecorder() is NoHistoryRecorder)
    }

    /// Making a cover takes nothing down.
    @Test func makingACoverClosesNothing() throws {
        let closes = CoverCloses()
        _ = QuizCover(run: try QuizCoverSamples.runGoingOn(), starter: QuizCoverSamples.starterKeepingNothing(),
                      closeCover: { closes.count += 1 })
        #expect(closes.count == 0)
    }

    /// A cover is one showing: told apart by itself, never by its run, so a replay can swap the run
    /// and the cover stays up.
    @Test func aCoverIsToldApartByItself() throws {
        let run = try QuizCoverSamples.runGoingOn()
        let first = QuizCover(run: run, starter: QuizCoverSamples.starterKeepingNothing(), closeCover: {})
        let second = QuizCover(run: run, starter: QuizCoverSamples.starterKeepingNothing(), closeCover: {})
        #expect(first.id == ObjectIdentifier(first))
        #expect(first.id != second.id)
    }

    /// The cover is watched by its screen, and lives on the main actor with the run it shows.
    @Test func aCoverIsObservedOnTheMainActor() {
        requireObservable(QuizCover.self)
        requireSendable(QuizCover.self)
    }
}
