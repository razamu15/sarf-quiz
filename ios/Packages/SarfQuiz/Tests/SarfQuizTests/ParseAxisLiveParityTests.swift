// The parse rows live and retired in each standard plan, with each one's reason, are the JS's (Fixtures/plan-pools.json).

import Foundation
import SarfCore
import Testing
@testable import SarfQuiz

@Suite("Parse rows live and retired as in the JS")
struct ParseAxisLiveParityTests {
    /// plan-pools.json as `web-prototype/tools/dump-pool.mjs` writes it, the
    /// fields these tests read. Used by: the tests below.
    private struct Dump: Decodable {
        let pools: [DumpedPool]
    }

    /// One pool, under the JS's own names: for a parse plan, `live` and `dead`
    /// are the rows. Used by: Dump.
    private struct DumpedPool: Decodable {
        let name: String
        let plan: DumpedPlan
        let live: [String]
        let dead: [DumpedRetiredRow]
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

    /// One retired row, as relevance gives it. Used by: DumpedPool.
    private struct DumpedRetiredRow: Decodable, Equatable {
        let id: String
        let reason: String
    }

    private let parsePools: [DumpedPool]
    private let lexicon: LexiconService
    private let conjugation: ConjugationService

    init() throws {
        let dump = try JSONDecoder().decode(Dump.self, from: try Fixture.data(named: "plan-pools.json"))
        parsePools = dump.pools.filter { $0.plan.quizType == .identify }
        lexicon = try LexiconService.load()
        conjugation = try ConjugationService.load()
    }

    /// The sentence a retired row prints. Nil for a row that never retires.
    /// Used by: eachStandardPlansRowsAreTheJSs.
    private func reason(of rule: ParseAxisRule) -> String? {
        switch rule.liveRule {
        case .always:                                return nil
        case .whileChartCellsVary(_, let reason):    return reason
        case .whileDerivedNounsVary(_, let reason):  return reason
        }
    }

    /// The six standard plans are each dumped once as a parse session.
    @Test func theDumpHoldsSixParsePlans() {
        #expect(parsePools.count == 6)
        #expect(Set(parsePools.map(\.name)).count == 6)
    }

    /// In each plan, the rows live are the JS's, in card order, and the rows
    /// retired are the JS's, in card order, each with the JS's sentence.
    @Test func eachStandardPlansRowsAreTheJSs() throws {
        for dumped in parsePools {
            let pool = WordPool(plan: dumped.plan.quizPlan, lexicon: lexicon, conjugation: conjugation)
            let live = ParseAxisRule.all.filter { $0.liveRule.isLive(in: pool.contents) }
            let retired = try ParseAxisRule.all.filter { !$0.liveRule.isLive(in: pool.contents) }.map { rule in
                DumpedRetiredRow(id: rule.axis.rawValue,
                                 reason: try #require(reason(of: rule), "\(rule.axis) is retired with no reason"))
            }
            #expect(live.map(\.axis.rawValue) == dumped.live, "\(dumped.name)")
            #expect(retired == dumped.dead, "\(dumped.name)")
        }
    }

    /// The spec's table, typed out: which rows each plan asks.
    @Test func theSpecsTableOfLiveRows() {
        let expected: [String: [ParseAxis]] = [
            "first open": [.form, .tense, .doer],
            "+ majhūl": [.form, .tense, .voice, .doer],
            "drop the māḍī": [.form, .doer],
            "muḍāriʿ only, all three moods": [.form, .mood, .doer],
            "amr only": [.form, .doer],
            "every tense, both voices, all moods": [.form, .tense, .mood, .voice, .doer],
        ]
        for dumped in parsePools {
            let pool = WordPool(plan: dumped.plan.quizPlan, lexicon: lexicon, conjugation: conjugation)
            let live = ParseAxisRule.all.filter { $0.liveRule.isLive(in: pool.contents) }.map(\.axis)
            #expect(live == expected[dumped.name], "\(dumped.name)")
        }
    }

    /// Home's three drills: past and present, maʿrūf, marfūʿ. Sound and weak
    /// verbs ask the tense and the doer; the mazīd drill adds the form. None asks
    /// Voice. From a scratch run of `wordPool()` and `relevance()`.
    @Test func theDrillsRows() {
        let drill = { (verbTypes: Set<VerbType>, forms: Set<VerbForm>) in
            QuizPlan(quizType: .identify, tenses: [.madi, .mudari], voices: [.malum], moods: [.raf], forms: forms,
                     verbTypes: verbTypes, length: .fixed(5))
        }
        let weak: Set<VerbType> = [.mithalWaw, .mithalYa, .ajwafWaw, .ajwafYa, .naqisWaw, .naqisYa]
        let mazeed = Set(VerbForm.allCases).subtracting([.i])
        let cases: [(name: String, plan: QuizPlan, cells: Int, live: [ParseAxis])] = [
            ("sound verbs", drill([.salim, .mudaaf], [.i]), 1484, [.tense, .doer]),
            ("weak verbs", drill(weak, [.i]), 2184, [.tense, .doer]),
            ("mazīd", drill(weak.union([.salim, .mudaaf]), mazeed), 11312, [.form, .tense, .doer]),
        ]
        for drillCase in cases {
            let pool = WordPool(plan: drillCase.plan, lexicon: lexicon, conjugation: conjugation)
            #expect(pool.wordCount == drillCase.cells, "\(drillCase.name)")
            let live = ParseAxisRule.all.filter { $0.liveRule.isLive(in: pool.contents) }.map(\.axis)
            #expect(live == drillCase.live, "\(drillCase.name)")
        }
    }
}
