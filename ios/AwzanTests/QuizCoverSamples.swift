// What the quiz cover's tests share: a run made by hand, a starter whose runs keep nothing, and a stopped clock.

import Foundation
import SarfCore
import Testing
@testable import Awzan
// CHOICE: QuizRun's internal init, reached through @testable import, so a test
// can make a run before the starts are written.
@testable import SarfQuiz

/// The pieces a quiz cover is made of in the tests, each made by hand.
///
/// Used by: QuizCoverTests, QuizCoverPageTests, QuizRunStarterTests.
enum QuizCoverSamples {
    /// Practice's first-open plan for ten questions: sound verbs in forms I, II
    /// and X, past and present active marfūʿ, parsed.
    ///
    /// Used by: handMadeRun below.
    static let firstOpenPlan = QuizPlan(
        quizType: .identify, tenses: [.madi, .mudari], voices: [.malum], moods: [.raf],
        forms: [.i, .ii, .x], verbTypes: [.salim], length: .fixed(10))

    /// The moment the samples' clock reads.
    ///
    /// Used by: handMadeRun's and starterKeepingNothing's clocks, and the tests that read them.
    static let nineThirty = Date(timeIntervalSince1970: 1_793_784_600)   // 2026-11-04 09:30 UTC

    /// A Practice run of the first-open plan, made by hand: the parse card for
    /// تَنْصُرُ on screen, nothing answered, not ended. Its pool is walked from
    /// the bundled verbs.
    ///
    /// Used by: QuizCoverTests, QuizCoverPageTests.
    @MainActor
    static func handMadeRun() throws -> QuizRun {
        let pool = WordPool(plan: firstOpenPlan, lexicon: try LexiconService.load(),
                            conjugation: try ConjugationService.load())
        return QuizRun(
            sessionKind: .custom, pool: pool, source: .given, questions: [try SampleAnswers.parseCard()],
            currentIndex: 0, submission: .parse(picked: [:]), answers: [], endedAt: nil,
            recorder: NoHistoryRecorder(), now: { nineThirty })
    }

    /// A starter whose runs keep no history, draw from seed 7 and read 09:30.
    ///
    /// Used by: QuizCoverTests, QuizRunStarterTests.
    static func starterKeepingNothing() -> QuizRunStarter {
        QuizRunStarter(makeRecorder: { NoHistoryRecorder() }, random: SeededRandomSource(seed: 7),
                       now: { nineThirty })
    }
}
