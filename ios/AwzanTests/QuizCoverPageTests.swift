// Each page of the quiz cover keeps the run it shows, and says which screen it is.

import Testing
@testable import Awzan

@Suite("The quiz cover's pages") @MainActor
struct QuizCoverPageTests {
    /// The run is read off either page, so the page on screen and its run never disagree.
    @Test func eachPageKeepsItsRun() throws {
        let run = try QuizCoverSamples.handMadeRun()
        #expect(QuizCoverPage.quiz(run).run === run)
        #expect(QuizCoverPage.results(run).run === run)
    }

    /// The two pages by name: the cover's screen switches on them, so a renamed case stops this building.
    @Test func thePagesAreTheQuizAndResults() throws {
        let run = try QuizCoverSamples.handMadeRun()
        guard case .quiz(let asked) = QuizCoverPage.quiz(run) else {
            Issue.record("the quiz page is not the quiz")
            return
        }
        guard case .results(let finished) = QuizCoverPage.results(run) else {
            Issue.record("the results page is not Results")
            return
        }
        #expect(asked === run)
        #expect(finished === run)
    }
}
