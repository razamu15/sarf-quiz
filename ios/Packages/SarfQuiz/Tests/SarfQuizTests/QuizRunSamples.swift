// What the quiz run's tests share: a pool, a clock, a random source, a recorder that keeps what it is told, and answers.

import Foundation
import SarfCore
import Testing
@testable import SarfQuiz

/// The pieces a run is made of in the tests, each made by hand.
///
/// Used by: QuizRunTests, SessionRecorderTests.
enum QuizRunSamples {
    /// Practice's first-open plan for ten questions: sound verbs in forms I, II
    /// and X, past and present active marfūʿ, parsed.
    static let firstOpenPlan = QuizPlan(
        quizType: .identify, tenses: [.madi, .mudari], voices: [.malum], moods: [.raf],
        forms: [.i, .ii, .x], verbTypes: [.salim], length: .fixed(10))

    /// The same plan, endless.
    static let endlessPlan = QuizPlan(
        quizType: .identify, tenses: [.madi, .mudari], voices: [.malum], moods: [.raf],
        forms: [.i, .ii, .x], verbTypes: [.salim], length: .endless)

    /// A pool made by hand for `plan`, holding what `word-pool.js` finds for the
    /// first-open verbs.
    static func pool(_ plan: QuizPlan) throws -> WordPool {
        WordPool(
            plan: plan,
            candidates: try LexiconService.load().candidates(types: plan.verbTypes, forms: plan.forms),
            contents: .chartCells(ChartCellSummary(
                count: 1400, forms: [.i, .ii, .x], tenses: [.madi, .mudari], moods: [.raf], voices: [.malum],
                pronounSlots: Set(PronounSlot.allCases))),
            conjugation: try ConjugationService.load())
    }

    /// The moment every sample answer is given, and the run's clock reads.
    static let nineThirty = Date(timeIntervalSince1970: 1_793_784_600)   // 2026-11-04 09:30 UTC

    /// The parse card for تَنْصُرُ, answered with the doer row wrong.
    static func doerMissed() throws -> Answer {
        Answer(
            question: try QuestionSamples.parseCard(),
            given: .parse(rows: [AxisJudgement(axis: .doer, picked: [.pronounSlot(.p3fs)], isCorrect: false)]),
            isCorrect: false, answeredAt: nineThirty)
    }

    /// The typed question for يَنْصُرَ, answered right.
    static func typedRight() throws -> Answer {
        Answer(question: try QuestionSamples.produce(), given: .typed(text: "يَنْصُرَ", divergeAt: nil),
               isCorrect: true, answeredAt: nineThirty)
    }
}

// FUTURE FIX, seeded source in the run tests: use SeededRandomSource once the
// pool's unit adds it, and drop this one.
/// A source that steps through a fixed sequence: the same numbers on every run.
///
/// Used by: QuizRunTests, QuestionSourceTests, QuestionStreamTests, wherever a
/// stream needs a source.
struct SteppingRandomSource: RandomSource {
    var state: UInt64 = 0

    mutating func next() -> UInt64 {
        state &+= 0x9E37_79B9_7F4A_7C15
        return state
    }
}

/// A recorder that keeps a line for each thing it is told, in order.
///
/// Used by: QuizRunTests (a run keeps the recorder it was given),
/// SessionRecorderTests.
final class RecorderKeepingALog: SessionRecorder {
    private(set) var log: [String] = []

    func open(_ sessionKind: SessionKind, plan: QuizPlan, startedAt: Date) {
        log.append("open \(sessionKind.rawValue)")
    }

    func record(_ answer: Answer) {
        log.append("record \(answer.question.category.rawValue)")
    }

    func close(endedAt: Date) {
        log.append("close")
    }
}
