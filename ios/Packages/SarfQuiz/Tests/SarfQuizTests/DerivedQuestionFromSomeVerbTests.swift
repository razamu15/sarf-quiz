// The derived-noun questions' shared draw: verbs from the pool, up to 60, until one carries the question.

import SarfCore
import Testing
@testable import SarfQuiz

@Suite("The derived-noun questions' draw")
struct DerivedQuestionFromSomeVerbTests {
    private let samples: DerivedQuestionSamples

    init() throws {
        samples = try DerivedQuestionSamples()
    }

    /// The sound verbs of forms I, II and X. Used by: the tests below.
    private var soundPool: WordPool { samples.pool(verbTypes: [.salim], forms: [.i, .ii, .x]) }

    /// A pool of Form IX alone has no verbs: nothing is asked, and no maker is called.
    @Test func aPoolWithNoVerbsAsksNothing() {
        let pool = samples.pool(verbTypes: [.salim], forms: [.ix])
        #expect(pool.candidates.isEmpty)
        var random = SeededRandomSource(seed: 1)
        var calls = 0
        let question = derivedQuestionFromSomeVerb(in: pool, using: &random) { _, _, _ in
            calls += 1
            return nil
        }
        #expect(question == nil)
        #expect(calls == 0)
    }

    /// A maker that never makes one is asked about 60 verbs, then the draw gives up.
    @Test func itGivesUpAfter60Verbs() {
        var random = SeededRandomSource(seed: 2)
        var calls = 0
        let question = derivedQuestionFromSomeVerb(in: soundPool, using: &random) { _, _, _ in
            calls += 1
            return nil
        }
        #expect(question == nil)
        #expect(calls == 60)
    }

    /// The first question a maker makes is the one given back, and no verb is
    /// asked about after it.
    @Test func theFirstQuestionMadeIsGivenBack() throws {
        let pool = soundPool
        var random = SeededRandomSource(seed: 3)
        var calls = 0
        var made: Question?
        let question = derivedQuestionFromSomeVerb(in: pool, using: &random) { verb, pool, random in
            calls += 1
            guard calls == 5 else { return nil }
            made = derivedKindQuestion(about: verb, in: pool, using: &random)
            return made
        }
        #expect(question != nil)
        #expect(question == made)
        #expect(calls == 5)
    }

    /// Every verb handed to the maker is one of the pool's, picked at random, and
    /// the pool handed with it is the one drawn from.
    @Test func eachVerbIsOneOfThePoolsPickedAtRandom() {
        let pool = soundPool
        var random = SeededRandomSource(seed: 4)
        var asked: [RootInForm] = []
        _ = derivedQuestionFromSomeVerb(in: pool, using: &random) { verb, handed, _ in
            asked.append(verb)
            #expect(handed.plan == pool.plan && handed.candidates == pool.candidates)
            return nil
        }
        #expect(asked.allSatisfy(pool.candidates.contains))
        #expect(Set(asked).count > 10, "60 picks from 50 verbs land on more than ten of them")
    }

    // FUTURE FIX, a verb with no nouns: a lafīf pool asks nothing only while
    // lafīf has no engine. When it gets one, this test needs another pool whose
    // verbs have no nouns, or the three entries' nil on such a pool has no test.
    /// Lafīf has no engine yet, so its verbs have no nouns, and none of the three
    /// kinds can be asked of a pool of them.
    @Test func aPoolOfVerbsWithNoNounsAsksNoKind() {
        let pool = samples.pool(verbTypes: [.lafifMafruq, .lafifMaqrun], forms: Set(VerbForm.allCases))
        #expect(!pool.candidates.isEmpty)
        for seed: UInt64 in 0..<4 {
            var random = SeededRandomSource(seed: seed)
            #expect(derivedPickQuestion(from: pool, using: &random) == nil)
            #expect(derivedKindQuestion(from: pool, using: &random) == nil)
            #expect(derivedFormQuestion(from: pool, using: &random) == nil)
        }
    }
}
