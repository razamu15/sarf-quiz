// Relevance's and the count's assertions from web-prototype/test/smoke.mjs, ported as they are.
//
// Each check keeps its smoke.mjs message. The JS reads `possibleQuestions`; here it is `QuestionCount`. Checks on
// built quizzes wait for the builders.
//
// FUTURE FIX, the parse card's invariants: smoke.mjs's block on them builds 60 cards and checks each carries every
// live row in card order. It ports with the parse builder.

import SarfCore
import Testing
@testable import SarfQuiz

@Suite("Relevance, as smoke.mjs checks it")
struct RelevanceSmokeTests {
    private let lexicon: LexiconService
    private let conjugation: ConjugationService

    init() throws {
        lexicon = try LexiconService.load()
        conjugation = try ConjugationService.load()
    }

    /// The pool the JS's `poolOf` makes. Its defaults are `quizPlan()`'s, written
    /// out: past and present, maʿlūm, marfūʿ, Form I.
    ///
    /// Used by: the tests below.
    private func poolOf(_ quizType: QuizType, tenses: Set<Tense> = [.madi, .mudari], voices: Set<Voice> = [.malum],
                        moods: Set<Mood> = [.raf], forms: Set<VerbForm> = [.i], verbTypes: Set<VerbType>) -> WordPool {
        WordPool(plan: QuizPlan(quizType: quizType, tenses: tenses, voices: voices, moods: moods, forms: forms,
                                verbTypes: verbTypes, length: .fixed(10)),
                 lexicon: lexicon, conjugation: conjugation)
    }

    /// The number a count carries, whatever its unit. Used by: the count tests below.
    private func possibleQuestions(_ pool: WordPool) -> Int {
        switch QuestionCount(of: pool) {
        case .words(let count):     return count
        case .questions(let count): return count
        }
    }

    /// A question is dead when the property it asks about is constant across the
    /// pool the plan admits. Here the check is that the doer is the one live row.
    ///
    /// FUTURE FIX, the narrow plan's 40 cards: the JS also builds 40 cards from
    /// the narrow plan and checks each asks the doer row alone. It ports with the
    /// parse builder.
    @Test func aNarrowPlanRetiresWhatItCannotTellApart() {
        let narrowPool = poolOf(.identify, tenses: [.mudari], voices: [.malum], moods: [.raf], forms: [.i],
                                verbTypes: [.salim])
        let r = Relevance(of: narrowPool, droppedForSession: [])
        let liveIds = r.liveCategories
        let deadIds = r.retired.map(\.judgementCategory)
        #expect(!liveIds.contains(.tense) && deadIds.contains(.tense), "one tense selected → the tense axis is retired")
        #expect(!liveIds.contains(.voice) && deadIds.contains(.voice), "one voice reachable → the voice axis is retired")
        #expect(!liveIds.contains(.mood), "one iʿrāb state → the iʿrāb axis is retired")
        #expect(liveIds.contains(.doer), "the doer axis survives — no plan can pin a pronoun")
        #expect(r.retired.allSatisfy { retired in
            switch retired.reason {
            case .fewerThanTwoAnswers(let sentence): return !sentence.isEmpty
            case .noWordFitsEveryRow:                return true
            }
        }, "every retired axis can say why")
        #expect(liveIds == [.doer], "a one-form muḍāriʿ-only quiz asks the doer row and nothing else")

        #expect(QuestionCount(of: narrowPool) == .words(narrowPool.wordCount),
                "identify counts WORDS — one parse card per cell, never cells × axes")
        let narrowDerived = poolOf(.derived, tenses: [.mudari], voices: [.malum], moods: [.raf], forms: [.i],
                                   verbTypes: [.salim])
        #expect(possibleQuestions(narrowDerived)
            == narrowDerived.wordCount * Relevance(of: narrowDerived, droppedForSession: []).liveCategories.count,
                "the other three types still count cells × live kinds")
    }

    /// Widening a row brings a question back — the property the panel promises.
    @Test func aWidePlanAsksEveryAxis() {
        let wide = poolOf(.identify, tenses: [.madi, .mudari], voices: [.malum, .majhul], moods: [.raf, .nasb],
                          forms: [.i, .ii], verbTypes: [.salim])
        let ids = Relevance(of: wide, droppedForSession: []).liveCategories
        let parseAxisIds = ParseAxis.allCases.map(JudgementCategory.init)
        #expect(parseAxisIds.allSatisfy { ids.contains($0) },
                "a wide plan asks all five axes — form, tense, iʿrāb, voice and doer")
        #expect(ids == parseAxisIds, "and in card order, which is the order a word is read in")
    }

    /// The bāb is no longer drilled.
    ///
    /// FUTURE FIX, the bāb in every explanation: the JS also checks that every
    /// parse card's explanation teaches it. It ports with the parse builder.
    @Test func thereIsNoBabQuestion() throws {
        let pastOnly = poolOf(.identify, tenses: [.madi], voices: [.malum, .majhul], moods: [], forms: [.i],
                              verbTypes: [.salim])
        let r = Relevance(of: pastOnly, droppedForSession: [])
        #expect(!r.liveCategories.contains { $0.rawValue == "bab" }
            && !r.retired.contains { $0.judgementCategory.rawValue == "bab" },
                "there is no bāb question any more, live or retired (D-76)")
        guard case .chartCells(let cells) = pastOnly.contents else {
            Issue.record("a parse pool holds chart cells")
            return
        }
        #expect(!Mirror(reflecting: cells).children.contains { $0.label == "babs" },
                "and the pool no longer counts abwāb — its only reader was that question")
    }

    /// The same rule fixes the derived-noun quiz: one form ticked, and "which form
    /// is this derivative from?" already has its answer.
    ///
    /// FUTURE FIX, a single-form derived quiz: the JS also builds 20 questions
    /// from one form and checks none asks which form. It ports with the
    /// derived-noun builders.
    @Test func oneFormRetiresTheDerivedFormQuestion() {
        let one = poolOf(.derived, forms: [.i], verbTypes: [.salim])
        let many = poolOf(.derived, forms: [.i, .ii, .x], verbTypes: [.salim])
        #expect(!Relevance(of: one, droppedForSession: []).liveCategories.contains(.derivedForm),
                "one form selected → the derived-form question is retired")
        #expect(Relevance(of: many, droppedForSession: []).liveCategories.contains(.derivedForm),
                "three forms selected → the derived-form question is live")
    }

    /// Producing a word is never a coin flip, however narrow the plan.
    @Test func writeTheWordSurvivesAnyConfiguration() {
        let narrowestPool = poolOf(.produce, tenses: [.mudari], voices: [.malum], moods: [.raf], forms: [.i],
                                   verbTypes: [.salim])
        let r = Relevance(of: narrowestPool, droppedForSession: [])
        #expect(r.liveCategories.count == 1 && r.retired.isEmpty, "write-the-word survives any configuration")
    }

    /// Extra moods widen the from-meaning pool rather than being collapsed away.
    ///
    /// FUTURE FIX, from-meaning's three moods: the JS also builds 90 questions
    /// from all three moods and checks they draw each one. It ports with the
    /// from-meaning builder.
    @Test func moreIrabStatesGrowTheFromMeaningPool() {
        let one = possibleQuestions(poolOf(.fromMeaning, tenses: [.mudari], voices: [.malum], moods: [.raf],
                                           forms: [.i], verbTypes: [.salim]))
        let all = possibleQuestions(poolOf(.fromMeaning, tenses: [.mudari], voices: [.malum],
                                           moods: [.raf, .nasb, .jazm], forms: [.i], verbTypes: [.salim]))
        #expect(all > one, "selecting more iʿrāb states grows the fromMeaning pool")
    }

    /// The count under Start is real: a narrow plan reports fewer than a wide
    /// one, and an impossible one reports zero.
    @Test func theCountUnderStartIsReal() {
        let narrow = possibleQuestions(poolOf(.produce, tenses: [.madi], voices: [.malum], moods: [], forms: [.i],
                                              verbTypes: [.salim]))
        let wide = possibleQuestions(poolOf(.produce, tenses: [.madi, .mudari], voices: [.malum, .majhul],
                                            moods: [.raf, .nasb, .jazm], forms: [.i], verbTypes: [.salim]))
        #expect(narrow > 0 && wide > narrow, "possibleQuestions grows with the selection")
        #expect(possibleQuestions(poolOf(.identify, tenses: [.amr], voices: [], moods: [], forms: [.ix],
                                         verbTypes: [.salim])) == 0,
                "possibleQuestions is 0 for a selection that can produce nothing")
    }
}
