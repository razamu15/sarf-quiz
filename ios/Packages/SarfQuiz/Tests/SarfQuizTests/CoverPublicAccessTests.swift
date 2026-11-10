// What the app makes, reads and calls of the quiz cover, through a plain import: one made internal, or renamed, stops this building.

import SarfQuiz   // not @testable: this file sees SarfQuiz as the app does
import Testing

@Suite("What the app sees of the quiz cover") @MainActor
struct CoverPublicAccessTests {
    /// The app makes the one starter at launch and a cover for each run it starts, then reads the page and
    /// its run. A cover always has a run, so a run read as optional stops this building. The run is made in
    /// a file that can name its source; this one can't.
    @Test func theAppMakesACoverAndReadsIt() throws {
        let run = try QuizCoverSamples.runGoingOn()
        let starter = QuizRunStarter(makeRecorder: { NoHistoryRecorder() }, random: SeededRandomSource(seed: 7),
                                     now: { QuizCoverSamples.nineThirty })
        let cover = QuizCover(run: run, starter: starter, closeCover: {})
        guard case .quiz(let shown) = cover.page else {
            Issue.record("a new cover does not show the quiz")
            return
        }
        // Typed reads, because === would quietly take a QuizRun? on either side.
        let onThePage: QuizRun = cover.page.run
        let onScreen: QuizRun = cover.run
        #expect(shown === run)
        #expect(onThePage === run)
        #expect(onScreen === run)
        #expect(cover.id == ObjectIdentifier(cover))
    }

    /// The five intents the screens call and the start the app model calls, by name and type. Each closure
    /// is made and never called, because every body stops until it is written. A renamed intent, a changed
    /// label, a lost answer, or a start that can't answer nil stops this building.
    @Test func theAppCallsTheIntentsAndTheStart() {
        let _: @MainActor (QuizCover) -> Void = { $0.finish() }
        let _: @MainActor (QuizCover) -> Void = { $0.quit() }
        let _: @MainActor (QuizCover) -> Void = { $0.close() }
        let _: @MainActor (QuizCover) -> Bool = { $0.sameSetupAgain() }
        let _: @MainActor (QuizCover, [Question]) -> Void = { $0.drillAgain($1) }
        // A guard let, because Swift would quietly make a plain QuizRun optional to fit the closure's type.
        let _: @MainActor (QuizRunStarter, WordPool, SessionKind) -> QuizRun? = {
            guard let run = $0.start(drawingFrom: $1, as: $2) else { return nil }
            return run
        }
    }
}
