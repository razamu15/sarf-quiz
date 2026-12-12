// What the quiz run's tests share: two plans, a pool, a run made by hand, a clock, two answers, and the right picks.

import Foundation
import SarfCore
import Testing
@testable import SarfQuiz

/// The pieces a run is made of in the tests, each made by hand.
///
/// Used by: QuizRunTests, QuizRunObservationTests, RunPublicAccessTests, SessionRecorderTests,
/// QuizRunStartTests, QuizRunAnsweringTests, QuizRunStopTests, QuestionDispatchTests,
/// QuestionStreamNextTests, QuestionStreamSmokeTests, TipLookupSweepTests.
enum QuizRunSamples {
    /// Practice's first-open plan for ten questions: sound verbs in forms I, II
    /// and X, past and present active marfūʿ, parsed.
    ///
    /// Used by: handMadeRun below (the plan unless it is told another), QuizRunTests (every run of a set
    /// length), RunPublicAccessTests (the plan the app reads, and a session opening), SessionRecorderTests (the
    /// plan a session opens with), the drawing tests (QuestionDispatchTests, QuestionStreamNextTests,
    /// QuizRunStartTests, QuizRunAnsweringTests: the pool they walk), QuizRunStopTests (a set length).
    static let firstOpenPlan = QuizPlan(
        quizType: .identify, tenses: [.madi, .mudari], voices: [.malum], moods: [.raf],
        forms: [.i, .ii, .x], verbTypes: [.salim], derivedNounTypes: Set(DerivedNounType.allCases), length: .fixed(10))

    /// The same plan, endless.
    ///
    /// Used by: QuizRunTests (the endless runs, and the misses of one), SessionRecorderTests (an endless
    /// session opening), QuizRunStartTests and QuizRunAnsweringTests (an endless start), QuizRunStopTests (a
    /// plan that doesn't go with its session).
    static let endlessPlan = QuizPlan(
        quizType: .identify, tenses: [.madi, .mudari], voices: [.malum], moods: [.raf],
        forms: [.i, .ii, .x], verbTypes: [.salim], derivedNounTypes: Set(DerivedNounType.allCases), length: .endless)

    /// A pool made by hand for `plan`, holding what `word-pool.js` finds for the
    /// first-open verbs: 1,400 cells.
    ///
    /// Used by: handMadeRun below, QuizRunTests (the run made field by field), QuizRunStartTests,
    /// QuizRunAnsweringTests and QuizRunStopTests (the pool a given run keeps; a start that stops before drawing).
    static func pool(_ plan: QuizPlan) throws -> WordPool {
        WordPool(
            plan: plan,
            candidates: try LexiconService.load().candidates(types: plan.verbTypes, forms: plan.forms),
            contents: .chartCells(ChartCellSummary(
                count: 1400, forms: [.i, .ii, .x], tenses: [.madi, .mudari], moods: [.raf], voices: [.malum],
                pronounSlots: Set(PronounSlot.allCases))),
            conjugation: try ConjugationService.load())
    }

    /// A custom run made by hand: the question at `currentIndex` on screen,
    /// nothing picked yet, nothing answered unless `answers` says so, and the
    /// clock stopped at nine thirty. Its questions are given unless `source`
    /// says otherwise.
    ///
    /// Used by: QuizRunTests (every run but the first), QuizRunObservationTests
    /// (the run a view reads), RunPublicAccessTests (the run the app reads),
    /// QuizRunAnsweringTests (an endless run with its next already drawn).
    @MainActor
    static func handMadeRun(source: QuestionSource = .given, plan: QuizPlan = firstOpenPlan, questions: [Question],
                            currentIndex: Int = 0, answers: [Answer] = [],
                            recorder: any SessionRecorder = NoHistoryRecorder()) throws -> QuizRun {
        QuizRun(
            sessionKind: .custom, pool: try pool(plan), source: source, questions: questions,
            currentIndex: currentIndex, submission: .parse(picked: [:]), answers: answers, endedAt: nil,
            recorder: recorder, now: { nineThirty })
    }

    /// The moment every sample answer is given, and the run's clock reads.
    ///
    /// Used by: the two answers and handMadeRun's clock below, QuizRunTests (the clock, the end),
    /// QuizRunObservationTests (the end), RunPublicAccessTests and SessionRecorderTests (each date told), the
    /// start, answering and stop tests (each run's clock), TipLookupSweepTests (each answer's date).
    static let nineThirty = Date(timeIntervalSince1970: 1_793_784_600)   // 2026-11-04 09:30 UTC

    /// The parse card for تَنْصُرُ, answered with the doer row wrong.
    ///
    /// Used by: QuizRunTests (a miss, and the score), QuizRunObservationTests (an answer added),
    /// RunPublicAccessTests (the answers the app reads), SessionRecorderTests (an answer recorded).
    static func doerMissed() throws -> Answer {
        Answer(
            question: try QuestionSamples.parseCard(),
            given: .parse(rows: [AxisJudgement(axis: .doer, picked: [.pronounSlot(.p3fs)], isCorrect: false)]),
            isCorrect: false, answeredAt: nineThirty)
    }

    /// Picks or types the right answer to the question on screen, through the
    /// run's own intents: every right option, the accepted word, or every row's
    /// right chips.
    ///
    /// Used by: QuizRunAnsweringTests and QuizRunStopTests, before each check.
    @MainActor
    static func answerRight(_ run: QuizRun) {
        switch run.currentQuestion.response {
        case .choice(_, let options):
            for option in options where option.isCorrect { run.pick(option.key) }
        case .typed(let acceptedWord):
            run.enterText(acceptedWord)
        case .parse(let rows):
            for row in rows {
                for key in row.correctKeys { run.pick(key, in: row.axis) }
            }
        }
    }

    /// The typed question for يَنْصُرَ, answered right.
    ///
    /// Used by: QuizRunTests (the last answer, and the score), RunPublicAccessTests (the answers the app reads,
    /// and one recorded), SessionRecorderTests (an answer recorded).
    static func typedRight() throws -> Answer {
        Answer(question: try QuestionSamples.produce(), given: .typed(text: "يَنْصُرَ", divergeAt: nil),
               isCorrect: true, answeredAt: nineThirty)
    }
}
