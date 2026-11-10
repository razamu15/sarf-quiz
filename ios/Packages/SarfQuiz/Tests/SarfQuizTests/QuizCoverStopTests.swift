// The quiz cover stops the app on an intent it can't do: one for the other page, a finish with a question left, a drill of no misses.

import Testing
@testable import SarfQuiz

// The iOS simulator has no exit tests, so these run only under `swift test` on the Mac.
#if os(macOS)

// FUTURE FIX, the stop messages: every intent's body is still a stub, which stops
// with its own message, so each message check is a known issue. Take the wrapper
// off once the bodies are written; left on, it fails, as the issue is gone.
/// Expects a process the test stopped to have said `message` as it stopped.
///
/// Used by: the tests below.
private func expectStopped(saying message: String, in result: ExitTest.Result?,
                           sourceLocation: SourceLocation = #_sourceLocation) {
    withKnownIssue("the intent's body is still a stub") {
        #expect(standardError(result).contains(message), sourceLocation: sourceLocation)
    }
}

@Suite("The quiz cover stops on an intent it can't do")
struct QuizCoverStopTests {
    /// The run ended when Results appeared, so there is nothing to finish.
    @Test func finishingOnResultsStops() async {
        let result = await #expect(processExitsWith: .failure, observing: [\.standardErrorContent]) {
            try await MainActor.run { try QuizCoverSamples.coverOnResults().finish() }
        }
        expectStopped(saying: "finish() is for the quiz page", in: result)
    }

    /// A run of a set length, one question long, with that question not yet answered: only End quiz
    /// ends a run early, and only an endless run shows it.
    @Test func finishingWithAQuestionLeftStops() async {
        let result = await #expect(processExitsWith: .failure, observing: [\.standardErrorContent]) {
            try await MainActor.run { try QuizCoverSamples.coverOnTheQuiz().finish() }
        }
        expectStopped(saying: "finish() with a question left in a run of a set length", in: result)
    }

    /// Results has no ✕: Done closes it.
    @Test func quittingOnResultsStops() async {
        let result = await #expect(processExitsWith: .failure, observing: [\.standardErrorContent]) {
            try await MainActor.run { try QuizCoverSamples.coverOnResults().quit() }
        }
        expectStopped(saying: "quit() is for the quiz page", in: result)
    }

    /// Done is Results' button. A close from the quiz would take the cover down with the run still going.
    @Test func closingOnTheQuizStops() async {
        let result = await #expect(processExitsWith: .failure, observing: [\.standardErrorContent]) {
            try await MainActor.run { try QuizCoverSamples.coverOnTheQuiz().close() }
        }
        expectStopped(saying: "close() is for Results", in: result)
    }

    /// Same setup again is Results' button: the run on the quiz page is still going.
    @Test func sameSetupAgainOnTheQuizStops() async {
        let result = await #expect(processExitsWith: .failure, observing: [\.standardErrorContent]) {
            try await MainActor.run { _ = try QuizCoverSamples.coverOnTheQuiz().sameSetupAgain() }
        }
        expectStopped(saying: "sameSetupAgain() is for Results", in: result)
    }

    /// Drill these again is Results' button, here with a miss to drill, so only the page is wrong.
    @Test func drillingAgainOnTheQuizStops() async {
        let result = await #expect(processExitsWith: .failure, observing: [\.standardErrorContent]) {
            let missed = try QuestionSamples.parseCard()
            try await MainActor.run { try QuizCoverSamples.coverOnTheQuiz().drillAgain([missed]) }
        }
        expectStopped(saying: "drillAgain(_:) is for Results", in: result)
    }

    /// Results shows Drill these again only with a miss.
    @Test func drillingNoMissesStops() async {
        let result = await #expect(processExitsWith: .failure, observing: [\.standardErrorContent]) {
            try await MainActor.run { try QuizCoverSamples.coverOnResults().drillAgain([]) }
        }
        expectStopped(saying: "drillAgain(_:) with no misses", in: result)
    }
}
#endif
