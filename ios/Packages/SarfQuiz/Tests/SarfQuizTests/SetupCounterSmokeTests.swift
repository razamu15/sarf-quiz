// The Practice count's assertions from web-prototype/test/smoke.mjs, ported as they are, through the counter.
//
// Each check keeps its smoke.mjs message. The JS reads `possibleQuestions(pool)`; here it is the counter's
// `questionCount`, the number the setup bar shows.

import SarfCore
import Testing
@testable import SarfQuiz

@Suite("The Practice count, as smoke.mjs checks it")
struct SetupCounterSmokeTests {
    private let counter: SetupCounter

    init() throws {
        counter = SetupCounter(lexicon: try LexiconService.load(), conjugation: try ConjugationService.load())
    }

    /// The count the JS's `poolOf` plan gives. Its defaults are `quizPlan()`'s,
    /// written out: past and present, maʿlūm, marfūʿ, Form I.
    ///
    /// Used by: the tests below.
    private func countOf(_ quizType: QuizType, tenses: Set<Tense> = [.madi, .mudari], voices: Set<Voice> = [.malum],
                         moods: Set<Mood> = [.raf], forms: Set<VerbForm> = [.i], verbTypes: Set<VerbType>)
        -> CountedSetup {
        counter.count(QuizPlan(quizType: quizType, tenses: tenses, voices: voices, moods: moods, forms: forms,
                               verbTypes: verbTypes, derivedNounTypes: Set(DerivedNounType.allCases), length: .fixed(10)))
    }

    /// The number a count carries, whatever its unit. Used by: the tests below.
    private func possibleQuestions(_ counted: CountedSetup) -> Int {
        switch counted.questionCount {
        case .words(let count):     return count
        case .questions(let count): return count
        }
    }

    /// One parse card per word, so the count is the pool's real cells, not
    /// cells × rows. The other three types still multiply by their live kinds.
    @Test func identifyCountsWords() {
        let narrow = countOf(.identify, tenses: [.mudari], voices: [.malum], moods: [.raf], forms: [.i],
                             verbTypes: [.salim])
        #expect(narrow.questionCount == .words(narrow.pool.wordCount),
                "identify counts WORDS — one parse card per cell, never cells × axes")
        let narrowDerived = countOf(.derived, tenses: [.mudari], voices: [.malum], moods: [.raf], forms: [.i],
                                    verbTypes: [.salim])
        #expect(possibleQuestions(narrowDerived)
            == narrowDerived.pool.wordCount * narrowDerived.relevance.liveCategories.count,
                "the other three types still count cells × live kinds")
    }

    /// Extra moods widen the from-meaning pool rather than being collapsed away.
    @Test func moreIrabStatesGrowTheFromMeaningPool() {
        let one = possibleQuestions(countOf(.fromMeaning, tenses: [.mudari], voices: [.malum], moods: [.raf],
                                            forms: [.i], verbTypes: [.salim]))
        let all = possibleQuestions(countOf(.fromMeaning, tenses: [.mudari], voices: [.malum],
                                            moods: [.raf, .nasb, .jazm], forms: [.i], verbTypes: [.salim]))
        #expect(all > one, "selecting more iʿrāb states grows the fromMeaning pool")
    }

    /// The count under Start is real: a narrow plan reports fewer than a wide
    /// one, and an impossible one reports zero.
    @Test func theCountUnderStartIsReal() {
        let narrow = possibleQuestions(countOf(.produce, tenses: [.madi], voices: [.malum], moods: [], forms: [.i],
                                               verbTypes: [.salim]))
        let wide = possibleQuestions(countOf(.produce, tenses: [.madi, .mudari], voices: [.malum, .majhul],
                                             moods: [.raf, .nasb, .jazm], forms: [.i], verbTypes: [.salim]))
        #expect(narrow > 0 && wide > narrow, "possibleQuestions grows with the selection")
        #expect(possibleQuestions(countOf(.identify, tenses: [.amr], voices: [], moods: [], forms: [.ix],
                                          verbTypes: [.salim])) == 0,
                "possibleQuestions is 0 for a selection that can produce nothing")
    }
}
