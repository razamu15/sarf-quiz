// The pool the walk makes for each standard plan is the JS's (Fixtures/plan-pools.json): its verbs, its words and every value they take.

import Foundation
import SarfCore
import Testing
@testable import SarfQuiz

@Suite("Pools match the JS")
struct PoolParityTests {
    /// plan-pools.json as `web-prototype/tools/dump-pool.mjs` writes it. Each
    /// pool also holds relevance's live and dead rows and its question count;
    /// relevance's own tests read those.
    ///
    /// Used by: the tests below.
    private struct Dump: Decodable {
        let rootsHash: String
        let pools: [DumpedPool]
    }

    /// One pool, under the JS's own names. Used by: Dump.
    private struct DumpedPool: Decodable {
        let name: String
        let plan: DumpedPlan
        let candidates: Int
        let cells: Int
        let varies: Varies
    }

    /// `quizPlan()` as the JS writes it: `types` for verb types, `count` for a
    /// fixed length. Used by: DumpedPool.
    private struct DumpedPlan: Decodable {
        let quizType: QuizType
        let tenses: [Tense]
        let voices: [Voice]
        let moods: [Mood]
        let forms: [VerbForm]
        let types: [VerbType]
        let count: Int

        var quizPlan: QuizPlan {
            QuizPlan(quizType: quizType, tenses: Set(tenses), voices: Set(voices), moods: Set(moods),
                     forms: Set(forms), verbTypes: Set(types), length: .fixed(count))
        }
    }

    /// The JS's seven sets, in the order its walk met each value. A chart walk
    /// fills the first five, a derived walk the last two. Used by: DumpedPool.
    private struct Varies: Decodable {
        let tenses: [Tense]
        let voices: [Voice]
        let moods: [Mood]
        let slots: [PronounSlot]
        let forms: [VerbForm]
        let derivedKinds: [DerivedNounType]
        let derivedForms: [VerbForm]
    }

    /// The one field read from golden-corpus.json. Used by: theDumpIsOfTheBundledLexicon.
    private struct CorpusHash: Decodable {
        let rootsHash: String
    }

    private let dump: Dump
    private let lexicon: LexiconService
    private let conjugation: ConjugationService

    init() throws {
        dump = try JSONDecoder().decode(Dump.self, from: try Fixture.data(named: "plan-pools.json"))
        lexicon = try LexiconService.load()
        conjugation = try ConjugationService.load()
    }

    /// The dump was made from the lexicon this package reads. Checked first, so
    /// an edited lexicon fails here and not as two dozen wrong counts.
    @Test func theDumpIsOfTheBundledLexicon() throws {
        // ACCEPTED TRADE-OFF: SarfCore makes no hash public, so this reads its
        // bundle from beside this one, where SwiftPM writes every package's
        // resources. A move of SwiftPM's build folder fails here, loudly.
        let sarfCoreBundle = try #require(Bundle(url: Bundle.module.bundleURL
            .deletingLastPathComponent().appending(path: "SarfCore_SarfCore.bundle")),
            "SarfCore's resources are not beside this test bundle")
        let corpusURL = try #require(sarfCoreBundle.url(forResource: "golden-corpus", withExtension: "json"))
        let corpus = try JSONDecoder().decode(CorpusHash.self, from: try Data(contentsOf: corpusURL))
        #expect(dump.rootsHash == corpus.rootsHash, "stale: regenerate with node web-prototype/tools/dump-pool.mjs")
    }

    /// The six setups `03-practice.md` measures, typed out: sound verbs in forms
    /// I, II and X, and these tenses, voices and moods.
    ///
    /// Used by: theDumpHoldsTheSixStandardPlansAsEveryQuizType.
    private static let standardPlans: [String: (tenses: Set<Tense>, voices: Set<Voice>, moods: Set<Mood>)] = [
        "first open": ([.madi, .mudari], [.malum], [.raf]),
        "+ majhūl": ([.madi, .mudari], [.malum, .majhul], [.raf]),
        "drop the māḍī": ([.mudari], [.malum], [.raf]),
        "muḍāriʿ only, all three moods": ([.mudari], [.malum], [.raf, .nasb, .jazm]),
        "amr only": ([.amr], [.malum], [.raf]),
        "every tense, both voices, all moods": ([.madi, .mudari, .amr], [.malum, .majhul], [.raf, .nasb, .jazm]),
    ]

    /// The spec's six plans, each dumped once as every quiz type: 24 pools.
    @Test func theDumpHoldsTheSixStandardPlansAsEveryQuizType() throws {
        #expect(dump.pools.count == Self.standardPlans.count * QuizType.allCases.count)
        for (name, axes) in Self.standardPlans {
            let dumped = dump.pools.filter { $0.name == name }
            #expect(Set(dumped.map(\.plan.quizType)) == Set(QuizType.allCases), "\(name)")
            for pool in dumped {
                #expect(pool.plan.quizPlan == QuizPlan(
                    quizType: pool.plan.quizType, tenses: axes.tenses, voices: axes.voices, moods: axes.moods,
                    forms: [.i, .ii, .x], verbTypes: [.salim], length: .fixed(10)), "\(name)")
            }
        }
    }

    /// The same verbs, the same number of words, and every fact taking the same values.
    @Test func eachPoolIsTheJSPool() {
        for dumped in dump.pools {
            let label = Comment(rawValue: "\(dumped.name), \(dumped.plan.quizType)")
            let pool = WordPool(plan: dumped.plan.quizPlan, lexicon: lexicon, conjugation: conjugation)
            #expect(pool.candidates.count == dumped.candidates, label)
            #expect(pool.wordCount == dumped.cells, label)

            switch pool.contents {
            case .chartCells(let cells):
                #expect(dumped.plan.quizType != .derived, label)
                #expect(cells.count == dumped.cells, label)
                #expect(cells.forms == Set(dumped.varies.forms), label)
                #expect(cells.tenses == Set(dumped.varies.tenses), label)
                #expect(cells.moods == Set(dumped.varies.moods), label)
                #expect(cells.voices == Set(dumped.varies.voices), label)
                #expect(cells.pronounSlots == Set(dumped.varies.slots), label)
                // A chart pool has no derived-noun facts; the JS's are left empty.
                #expect(dumped.varies.derivedKinds.isEmpty && dumped.varies.derivedForms.isEmpty, label)

            case .derivedNouns(let nouns):
                #expect(dumped.plan.quizType == .derived, label)
                #expect(nouns.count == dumped.cells, label)
                #expect(nouns.derivedNounTypes == Set(dumped.varies.derivedKinds), label)
                #expect(nouns.forms == Set(dumped.varies.derivedForms), label)
                // A derived pool has no chart-cell facts; the JS's are left empty.
                #expect(dumped.varies.tenses.isEmpty && dumped.varies.voices.isEmpty
                    && dumped.varies.moods.isEmpty && dumped.varies.slots.isEmpty
                    && dumped.varies.forms.isEmpty, label)
            }
        }
    }
}
