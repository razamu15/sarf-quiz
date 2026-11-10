// A run starter keeps the three things every run is handed (how to make its recorder, the random source, the clock), and has two starts.

import Foundation
import Testing
@testable import SarfQuiz

/// Counts the recorders a starter has made.
///
/// Used by: aStarterKeepsWhatItWasMadeWith below.
@MainActor
private final class RecordersMade {
    var count = 0
}

@Suite("What every run is started with") @MainActor
struct QuizRunStarterTests {
    /// Every stored field, read back by name: a rename stops the tests building. The recorder is made
    /// when asked, one for each run, so none is made before.
    @Test func aStarterKeepsWhatItWasMadeWith() {
        let made = RecordersMade()
        let starter = QuizRunStarter(
            makeRecorder: {
                made.count += 1
                return NoHistoryRecorder()
            },
            random: SeededRandomSource(seed: 7), now: { QuizCoverSamples.nineThirty })
        #expect(made.count == 0)
        #expect(starter.makeRecorder() is NoHistoryRecorder)
        #expect(made.count == 1)
        #expect(starter.now() == QuizCoverSamples.nineThirty)
        var kept = starter.random
        var seven = SeededRandomSource(seed: 7)
        #expect(kept.next() == seven.next())
    }

    /// The cover's start for Drill these again, by name and type. The closure is made and never called,
    /// because the body stops until it is written. The app's start is pinned in CoverPublicAccessTests.
    @Test func theCoverStartsARunOfGivenQuestions() {
        let _: @MainActor (QuizRunStarter, [Question], WordPool) -> QuizRun = { $0.start(asking: $1, from: $2) }
    }
}
