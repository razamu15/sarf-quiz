// The pools the run's drawing tests draw from: plans walked over the bundled lexicon, and three pools made by hand.

import SarfCore
import Testing
@testable import SarfQuiz

/// Plans the drawing tests start runs from, their pools walked as the app walks
/// them, and three small pools made by hand for the cases no walked pool reaches.
///
///     RunPools.walked(QuizRunSamples.firstOpenPlan)    1,400 cells, as Practice first opens
///     RunPools.nasaraInThePast(length: .fixed(20))     نصر I's past active: 13 words
///     RunPools.voiceNoWordHas(length: .fixed(5))       Voice live, but no word has a passive
///
/// Used by: QuestionDispatchTests, QuestionStreamNextTests, QuestionStreamSmokeTests,
/// QuizRunStartTests, QuizRunAnsweringTests, TipLookupSweepTests.
enum RunPools {
    /// The bundled lexicon and service, loaded once for every test that walks.
    private static let bundled = Result { (lexicon: try LexiconService.load(), conjugation: try ConjugationService.load()) }

    /// The pool `plan` walks to over the bundled lexicon.
    ///
    /// Used by: every walked pool below, and the tests' own plans.
    static func walked(_ plan: QuizPlan) throws -> WordPool {
        let (lexicon, conjugation) = try bundled.get()
        return WordPool(plan: plan, lexicon: lexicon, conjugation: conjugation)
    }

    /// The Sound verbs drill's plan, as Home plans it under the shipped gate: five
    /// parse cards of sālim and muḍāʿaf Form I verbs, past and present active marfūʿ.
    ///
    /// Used by: QuizRunStartTests (a drill never shows a word twice).
    static func drillPlan() throws -> QuizPlan {
        let (lexicon, conjugation) = try bundled.get()
        let playable = lexicon.availableTypes(gate: ContentGate(mahmuz: false, lafif: false), conjugation: conjugation)
        return DrillPreset.salim.plan(playableTypes: playable)
    }

    /// Practice's first-open plan asked another way: `quizType` over the same
    /// verbs and charts, of this length.
    ///
    /// Used by: the dispatch, stream, start and answering tests, for each kind of question;
    /// QuestionStreamSmokeTests (smoke.mjs's plan).
    static func firstOpenPlan(_ quizType: QuizType, length: QuizPlan.Length) -> QuizPlan {
        QuizPlan(quizType: quizType, tenses: [.madi, .mudari], voices: [.malum], moods: [.raf],
                 forms: [.i, .ii, .x], verbTypes: [.salim], derivedNounTypes: Set(DerivedNounType.allCases), length: length)
    }

    /// A pool with no verbs, whose cells say every row is live: nothing can be drawn.
    ///
    /// Used by: the tests of a start, a draw and a dispatch that find no word.
    static func empty(_ quizType: QuizType, length: QuizPlan.Length) throws -> WordPool {
        let plan = QuizPlan(quizType: quizType, tenses: [.madi, .mudari], voices: [.malum, .majhul],
                            moods: [.raf, .nasb], forms: [.i, .ii], verbTypes: [.salim], derivedNounTypes: Set(DerivedNounType.allCases), length: length)
        let contents: PoolContents
        switch quizType {
        case .derived:
            contents = .derivedNouns(DerivedNounSummary(
                count: 2, derivedNounTypes: Set(DerivedNounType.allCases), forms: [.i, .ii]))
        case .identify, .produce, .fromMeaning:
            contents = .chartCells(allRowsLive)
        }
        return WordPool(plan: plan, candidates: [], contents: contents, conjugation: try bundled.get().conjugation)
    }

    /// نصر in Form I alone, in the past active: thirteen words, one for each
    /// slot, but the two duals of you spelt alike.
    ///
    /// Used by: the tests of a pool that runs dry on repeats.
    static func nasaraInThePast(length: QuizPlan.Length) throws -> WordPool {
        let plan = QuizPlan(quizType: .identify, tenses: [.madi], voices: [.malum], moods: [.raf],
                            forms: [.i], verbTypes: [.salim], derivedNounTypes: Set(DerivedNounType.allCases), length: length)
        let walked = try walked(plan)
        return WordPool(plan: plan, candidates: walked.candidates.filter { $0.root.key == "نصر" },
                        contents: walked.contents, conjugation: walked.conjugation)
    }

    /// خرج in Form I alone, which has no passive, in a pool whose cells say both
    /// voices are there: Voice is live, but no word can be asked it.
    /// `nasaraEvery` puts نصر I among every that many verbs, so some words can.
    ///
    ///     voiceNoWordHas(length: .fixed(5))                    no word fits Voice and the doer
    ///     voiceNoWordHas(length: .fixed(5), nasaraEvery: 1_200)  about one draw in 15 finds one
    ///
    /// Used by: the tests of a row dropped for the session, and of one kept.
    static func voiceNoWordHas(length: QuizPlan.Length, tenses: Set<Tense> = [.madi, .mudari],
                               nasaraEvery: Int? = nil) throws -> WordPool {
        let plan = QuizPlan(quizType: .identify, tenses: tenses, voices: [.malum, .majhul], moods: [.raf],
                            forms: [.i], verbTypes: [.salim], derivedNounTypes: Set(DerivedNounType.allCases), length: length)
        let walked = try walked(plan)
        let kharaja = try #require(walked.candidates.first { $0.root.key == "خرج" })
        let nasara = try #require(walked.candidates.first { $0.root.key == "نصر" })
        let candidates: [RootInForm]
        switch nasaraEvery {
        case nil:              candidates = [kharaja]
        case let every?:       candidates = Array(repeating: kharaja, count: every - 1) + [nasara]
        }
        return WordPool(plan: plan, candidates: candidates,
                        contents: .chartCells(ChartCellSummary(
                            count: 50, forms: [.i], tenses: tenses, moods: tenses.contains(.mudari) ? [.raf] : [],
                            voices: [.malum, .majhul], pronounSlots: Set(PronounSlot.allCases))),
                        conjugation: walked.conjugation)
    }

    /// Cells that take two values of every fact, so relevance keeps every row live.
    ///
    /// Used by: empty(_:length:).
    private static let allRowsLive = ChartCellSummary(
        count: 2, forms: [.i, .ii], tenses: [.madi, .mudari], moods: [.raf, .nasb], voices: [.malum, .majhul],
        pronounSlots: Set(PronounSlot.allCases))
}
