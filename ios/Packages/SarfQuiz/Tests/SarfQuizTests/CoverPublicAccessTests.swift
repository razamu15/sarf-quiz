// What the app makes and reads of the quiz cover, through a plain import: an init or a read made internal stops this building.

import SarfQuiz   // not @testable: this file sees SarfQuiz as the app does
import Testing

@Suite("What the app sees of the quiz cover") @MainActor
struct CoverPublicAccessTests {
    /// The app makes the one starter at launch and a cover for each run it starts, then reads the page and
    /// its run. The run is made in a file that can name its source; this one can't.
    @Test func theAppMakesACoverAndReadsIt() throws {
        let run = try QuizCoverSamples.runGoingOn()
        let starter = QuizRunStarter(makeRecorder: { NoHistoryRecorder() }, random: SeededRandomSource(seed: 7),
                                     now: { QuizCoverSamples.nineThirty })
        let cover = QuizCover(run: run, starter: starter, closeCover: {})
        guard case .quiz(let shown) = cover.page else {
            Issue.record("a new cover does not show the quiz")
            return
        }
        #expect(shown === run)
        #expect(cover.page.run === run)
        #expect(cover.run === run)
        #expect(cover.id == ObjectIdentifier(cover))
    }
}
