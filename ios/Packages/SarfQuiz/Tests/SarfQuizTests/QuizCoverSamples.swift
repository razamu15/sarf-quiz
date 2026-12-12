// What the quiz cover's tests share: two runs made by hand, a starter whose runs keep nothing, and a cover on each page.

import Foundation
import SarfCore
import Testing
@testable import SarfQuiz

// CHOICE: the cover's own plan, clock and runs, beside QuizRunSamples', so the
// cover's tests and the run's each own their samples.
/// The pieces a quiz cover is made of in the tests, each made by hand.
///
/// Used by: QuizCoverTests, QuizCoverPageTests, QuizRunStarterTests,
/// CoverPublicAccessTests, QuizCoverStopTests.
enum QuizCoverSamples {
    /// Practice's first-open plan for ten questions: sound verbs in forms I, II
    /// and X, past and present active marfūʿ, parsed.
    ///
    /// Used by: run below.
    static let firstOpenPlan = QuizPlan(
        quizType: .identify, tenses: [.madi, .mudari], voices: [.malum], moods: [.raf],
        forms: [.i, .ii, .x], verbTypes: [.salim], derivedNounTypes: Set(DerivedNounType.allCases), length: .fixed(10))

    /// The moment the samples' clock reads.
    ///
    /// Used by: the runs' and starterKeepingNothing's clocks below, and the tests that read them.
    static let nineThirty = Date(timeIntervalSince1970: 1_793_784_600)   // 2026-11-04 09:30 UTC

    /// A Practice run of the first-open plan, asking the parse card for
    /// تَنْصُرُ, with `answers` given and ended at `endedAt`. Its pool is walked
    /// from the bundled verbs.
    ///
    /// Used by: runGoingOn and runEnded below.
    @MainActor
    private static func run(answers: [Answer], endedAt: Date?) throws -> QuizRun {
        let pool = WordPool(plan: firstOpenPlan, lexicon: try LexiconService.load(),
                            conjugation: try ConjugationService.load())
        return QuizRun(
            sessionKind: .custom, pool: pool, source: .given, questions: [try QuestionSamples.parseCard()],
            currentIndex: 0, submission: .parse(picked: [:]), answers: answers, endedAt: endedAt,
            recorder: NoHistoryRecorder(), now: { nineThirty })
    }

    /// The run on the quiz page: the تَنْصُرُ card on screen, nothing answered,
    /// not ended. A set length of one, with its one question left.
    ///
    /// Used by: QuizCoverTests, QuizCoverPageTests, CoverPublicAccessTests, coverOnTheQuiz below.
    @MainActor
    static func runGoingOn() throws -> QuizRun {
        try run(answers: [], endedAt: nil)
    }

    /// The run Results shows: the تَنْصُرُ card answered with the doer row
    /// wrong, ended at 09:30.
    ///
    /// Used by: QuizCoverTests, QuizCoverPageTests, coverOnResults below.
    @MainActor
    static func runEnded() throws -> QuizRun {
        let missed = Answer(
            question: try QuestionSamples.parseCard(),
            given: .parse(rows: [AxisJudgement(axis: .doer, picked: [.pronounSlot(.p3fs)], isCorrect: false)]),
            isCorrect: false, answeredAt: nineThirty)
        return try run(answers: [missed], endedAt: nineThirty)
    }

    /// A starter whose runs keep no history, draw from seed 7 and read 09:30.
    ///
    /// Used by: QuizCoverTests, the two covers below.
    static func starterKeepingNothing() -> QuizRunStarter {
        QuizRunStarter(makeRecorder: { NoHistoryRecorder() }, random: SeededRandomSource(seed: 7),
                       now: { nineThirty })
    }

    /// A cover on the quiz page of runGoingOn, as the app opens one. Closing it does nothing.
    ///
    /// Used by: QuizCoverStopTests (each intent that is for Results, and a finish with its question left).
    @MainActor
    static func coverOnTheQuiz() throws -> QuizCover {
        QuizCover(run: try runGoingOn(), starter: starterKeepingNothing(), closeCover: {})
    }

    /// A cover on the Results page of runEnded, made with the tests' init. Closing it does nothing.
    ///
    /// Used by: QuizCoverStopTests (each intent that is for the quiz, and a drill of no misses).
    @MainActor
    static func coverOnResults() throws -> QuizCover {
        QuizCover(page: .results(try runEnded()), starter: starterKeepingNothing(), closeCover: {})
    }
}
