// Each page of the quiz cover keeps the run it shows, and says which screen it is.

import Testing
@testable import SarfQuiz

@Suite("The quiz cover's pages") @MainActor
struct QuizCoverPageTests {
    /// The run is read off either page, so the page on screen and its run never disagree.
    @Test func eachPageKeepsItsRun() throws {
        let going = try QuizCoverSamples.runGoingOn()
        let ended = try QuizCoverSamples.runEnded()
        #expect(QuizCoverPage.quiz(going).run === going)
        #expect(QuizCoverPage.results(ended).run === ended)
    }

    /// The two pages by name: the cover's screen switches on them, so a renamed case stops this building.
    @Test func thePagesAreTheQuizAndResults() throws {
        let going = try QuizCoverSamples.runGoingOn()
        let ended = try QuizCoverSamples.runEnded()
        guard case .quiz(let asked) = QuizCoverPage.quiz(going) else {
            Issue.record("the quiz page is not the quiz")
            return
        }
        guard case .results(let finished) = QuizCoverPage.results(ended) else {
            Issue.record("the results page is not Results")
            return
        }
        #expect(asked === going)
        #expect(finished === ended)
    }
}
