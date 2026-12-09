// Quiz runs for the Quiz model's tests: seeded runs drawn from the bundled lexicon, runs of given questions, and one that drops Voice.

import Foundation
import SarfCore
import Testing
// CHOICE: SarfQuiz's internal inits, reached through @testable import, so a pool that
// drops a row and the hand-made questions are typed values.
@testable import SarfQuiz

/// Runs to drive the Quiz model through: drawn with a seeded source from Practice's
/// first-open verbs, or asking given questions, all with a stopped clock and a
/// recorder that keeps nothing.
///
///     QuizModelRuns.drawn(.identify, length: .fixed(5))      five parse cards
///     QuizModelRuns.asking([QuizModelQuestions.taNsuru()])   that one card
///     QuizModelRuns.droppingVoice(length: .fixed(5))         five cards, none asking Voice
///     QuizModelRuns.saying(dropped: [.doer, .voice])          five cards, its source naming two rows dropped
///
/// Used by: QuizModelTests, QuizModelBarTests, QuizModelAnswerAreaTests, QuizModelSheetTests,
/// QuizModelFieldLetGoTests, QuizModelQuestions.
@MainActor
enum QuizModelRuns {
    /// The bundled lexicon and service, loaded once for every test that walks a pool.
    private static let bundled = Result { (lexicon: try LexiconService.load(), conjugation: try ConjugationService.load()) }

    /// The bundled lexicon, loaded once.
    ///
    /// Used by: QuizModelQuestions.wordSpec, for the hand-made questions' words.
    static func lexicon() throws -> LexiconService {
        try bundled.get().lexicon
    }

    /// 2026-11-10 09:30 UTC: every date a test run reads.
    static let nineThirty = Date(timeIntervalSince1970: 1_794_303_000)

    /// Practice's first-open verbs and charts, asked as `quizType`, this long.
    ///
    /// Used by: drawn(_:length:seed:), asking(_:).
    static func firstOpenPlan(_ quizType: QuizType, length: QuizPlan.Length) -> QuizPlan {
        QuizPlan(quizType: quizType, tenses: [.madi, .mudari], voices: [.malum], moods: [.raf],
                 forms: [.i, .ii, .x], verbTypes: [.salim], length: length)
    }

    /// The pool `plan` walks to over the bundled lexicon.
    ///
    /// Used by: the runs below.
    static func walked(_ plan: QuizPlan) throws -> WordPool {
        let (lexicon, conjugation) = try bundled.get()
        return WordPool(plan: plan, lexicon: lexicon, conjugation: conjugation)
    }

    /// A run drawn from the first-open pool asked as `quizType`, with a seeded source.
    /// Practice starts it: custom for a set length, endless for endless.
    ///
    /// Used by: question(_:seed:), saying(dropped:), QuizModelBarTests, QuizModelTests'
    /// tests that go on to a second question, and QuizModelFieldLetGoTests' covers.
    static func drawn(_ quizType: QuizType, length: QuizPlan.Length, seed: UInt64 = 1) throws -> QuizRun {
        let sessionKind: SessionKind
        switch length {
        case .fixed:   sessionKind = .custom
        case .endless: sessionKind = .endless
        }
        return try #require(QuizRun.start(
            drawingFrom: try walked(firstOpenPlan(quizType, length: length)), as: sessionKind,
            recorder: NoHistoryRecorder(), random: SeededRandomSource(seed: seed), now: { nineThirty }))
    }

    /// A run that asks exactly these questions, as they were asked before.
    ///
    /// Used by: QuizModelTests, QuizModelAnswerAreaTests, QuizModelSheetTests.
    static func asking(_ questions: [Question]) throws -> QuizRun {
        QuizRun.start(asking: questions, from: try walked(firstOpenPlan(.identify, length: .fixed(5))),
                      recorder: NoHistoryRecorder(), now: { nineThirty })
    }

    /// The first question of `category` that a seeded run of thirty draws from the
    /// first-open verbs, asked as its quiz type.
    ///
    ///     question(.derivedForm)   →   a which-form question, its options shuffled by the seed
    ///
    /// Used by: QuizModelTests, for a question of each kind.
    static func question(_ category: QuestionCategory, seed: UInt64 = 1) throws -> Question {
        let run = try drawn(category.quizType, length: .fixed(30), seed: seed)
        return try #require(run.questions.first { $0.category == category },
                            "thirty draws gave no \(category) question")
    }

    /// خرج in Form I, which has no passive, in a pool whose cells say both voices are
    /// there: Voice is live, but no word fits it and the doer, so the run drops it.
    ///
    /// Used by: QuizModelBarTests, for the dropped row's line.
    static func droppingVoice(length: QuizPlan.Length) throws -> QuizRun {
        let plan = QuizPlan(quizType: .identify, tenses: [.madi], voices: [.malum, .majhul], moods: [.raf],
                            forms: [.i], verbTypes: [.salim], length: length)
        let walkedPool = try walked(plan)
        let kharaja = try #require(walkedPool.candidates.first { $0.root.key == "خرج" })
        let pool = WordPool(
            plan: plan, candidates: [kharaja],
            contents: .chartCells(ChartCellSummary(
                count: 13, forms: [.i], tenses: [.madi], moods: [], voices: [.malum, .majhul],
                pronounSlots: Set(PronounSlot.allCases))),
            conjugation: walkedPool.conjugation)
        let sessionKind: SessionKind
        switch length {
        case .fixed:   sessionKind = .custom
        case .endless: sessionKind = .endless
        }
        return try #require(QuizRun.start(drawingFrom: pool, as: sessionKind, recorder: NoHistoryRecorder(),
                                          random: SeededRandomSource(seed: 1), now: { nineThirty }))
    }

    // CHOICE: a run made by hand, because no pool on hand drops two rows. Its cards
    // still ask the rows its source names, which only the bar's line reads.
    /// The first-open parse cards in a run made by hand, whose source says these rows
    /// were dropped. The cards still ask every row: only what the bar reads off the
    /// source is under test.
    ///
    /// Used by: QuizModelBarTests, for the order the dropped rows are named in.
    static func saying(dropped: Set<ParseAxis>) throws -> QuizRun {
        let drawnRun = try drawn(.identify, length: .fixed(5))
        return QuizRun(sessionKind: .custom, pool: drawnRun.pool, source: .drawnAtStart(droppedForSession: dropped),
                       questions: drawnRun.questions, currentIndex: 0, submission: drawnRun.submission, answers: [],
                       endedAt: nil, recorder: NoHistoryRecorder(), now: { nineThirty })
    }
}
