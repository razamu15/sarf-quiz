// Relevance and the count are the JS's (Fixtures/plan-pools.json): every rule of both registries, and each standard plan's verdicts.

import Foundation
import SarfCore
import Testing
@testable import SarfQuiz

@Suite("Relevance matches the JS")
struct RelevanceParityTests {
    /// plan-pools.json as `web-prototype/tools/dump-pool.mjs` writes it, the
    /// fields these tests read. Used by: the tests below.
    private struct Dump: Decodable {
        let parseAxes: [DumpedRule]
        let questionRules: [DumpedRule]
        let pools: [DumpedPool]
    }

    /// One registry row, under the JS's own names. `quizType` is a question
    /// rule's; `always` is there only when true; `counts` names the `varies` set
    /// the rule counts. Used by: Dump.
    private struct DumpedRule: Decodable {
        let id: String
        let quizType: QuizType?
        let always: Bool?
        let reason: String?
        let counts: String?
    }

    /// One pool's verdicts, under the JS's own names. Used by: Dump.
    private struct DumpedPool: Decodable {
        let name: String
        let plan: DumpedPlan
        let live: [String]
        let dead: [DumpedRetiredRow]
        let possibleQuestions: Int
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

    /// One retired row or kind, as relevance gives it. Used by: DumpedPool.
    private struct DumpedRetiredRow: Decodable, Equatable {
        let id: String
        let reason: String
    }

    private let dump: Dump
    private let lexicon: LexiconService
    private let conjugation: ConjugationService

    init() throws {
        dump = try JSONDecoder().decode(Dump.self, from: try Fixture.data(named: "plan-pools.json"))
        lexicon = try LexiconService.load()
        conjugation = try ConjugationService.load()
    }

    /// The live rule a JS row says: always, or live while the named `varies` set
    /// takes two values, retiring with the row's reason. The JS's set names map
    /// to the Swift facts here.
    ///
    /// Used by: the two registry tests below.
    private func liveRule(of row: DumpedRule) throws -> LiveRule {
        if row.always == true {
            #expect(row.reason == nil && row.counts == nil, "\(row.id) is always live, and also retires")
            return .always
        }
        let reason = try #require(row.reason, "\(row.id) can retire, but has no reason")
        let counts = try #require(row.counts, "\(row.id) can retire, but counts nothing")
        let liveRule: LiveRule? = switch counts {
        case "forms":        .whileChartCellsVary(.forms, reason: reason)
        case "tenses":       .whileChartCellsVary(.tenses, reason: reason)
        case "moods":        .whileChartCellsVary(.moods, reason: reason)
        case "voices":       .whileChartCellsVary(.voices, reason: reason)
        case "slots":        .whileChartCellsVary(.pronounSlots, reason: reason)
        case "derivedKinds": .whileDerivedNounsVary(.derivedNounTypes, reason: reason)
        case "derivedForms": .whileDerivedNounsVary(.forms, reason: reason)
        default:             nil
        }
        return try #require(liveRule, "\(row.id) counts \(counts), which no Swift fact names")
    }

    /// The parse rows are the JS's axes, in card order: each one's id, the fact
    /// it counts and the sentence it retires with.
    @Test func everyParseRowIsTheJSs() throws {
        #expect(ParseAxisRule.all.map(\.axis.rawValue) == dump.parseAxes.map(\.id))
        for (rule, row) in zip(ParseAxisRule.all, dump.parseAxes) {
            #expect(rule.liveRule == (try liveRule(of: row)), "\(row.id)")
        }
    }

    /// The kinds of question are the JS's rules, in order, but for its parse
    /// rule: each one's id, quiz type, the fact it counts and its sentence.
    @Test func everyQuestionRuleIsTheJSs() throws {
        let jsKinds = dump.questionRules.filter { $0.id != QuestionCategory.parse.rawValue }
        #expect(QuestionRule.all.map(\.category.rawValue) == jsKinds.map(\.id))
        for (rule, row) in zip(QuestionRule.all, jsKinds) {
            #expect(rule.category.quizType == row.quizType, "\(row.id)")
            #expect(rule.liveRule == (try liveRule(of: row)), "\(row.id)")
        }
    }

    /// The JS's one rule with no Swift row is its parse rule, which relevance
    /// never reads: a parse session asks the rows.
    @Test func theJSsParseRuleHasNoRow() throws {
        let jsParse = dump.questionRules.filter { $0.id == QuestionCategory.parse.rawValue }
        #expect(jsParse.count == 1)
        #expect(jsParse.first?.quizType == .identify && jsParse.first?.always == true)
        #expect(!QuestionRule.all.contains { $0.category == .parse })
    }

    /// For each standard plan as each quiz type, what is live and what retired,
    /// with each sentence, in the JS's order, and its count in its unit.
    @Test func eachStandardPlansVerdictsAreTheJSs() {
        #expect(dump.pools.count == 24)
        for dumped in dump.pools {
            let label = Comment(rawValue: "\(dumped.name), \(dumped.plan.quizType)")
            let pool = WordPool(plan: dumped.plan.quizPlan, lexicon: lexicon, conjugation: conjugation)
            let relevance = Relevance(of: pool, droppedForSession: [])
            #expect(relevance.liveCategories.map(\.rawValue) == dumped.live, label)

            // Nothing is dropped, so every reason is the pool's sentence; any other is nil, and fails.
            let retired = relevance.retired.map { retiredRule -> DumpedRetiredRow? in
                guard case .fewerThanTwoAnswers(let sentence) = retiredRule.reason else { return nil }
                return DumpedRetiredRow(id: retiredRule.judgementCategory.rawValue, reason: sentence)
            }
            #expect(retired == dumped.dead.map(Optional.some), label)

            // A parse session counts words; the JS gives only the number.
            switch dumped.plan.quizType {
            case .identify:
                #expect(QuestionCount(of: pool) == .words(dumped.possibleQuestions), label)
            case .produce, .derived, .fromMeaning:
                #expect(QuestionCount(of: pool) == .questions(dumped.possibleQuestions), label)
            }
        }
    }

    /// Which case relevance is follows the quiz type, as the JS's isParse does.
    @Test func onlyAParsePlanGivesAParseCard() {
        for dumped in dump.pools {
            let pool = WordPool(plan: dumped.plan.quizPlan, lexicon: lexicon, conjugation: conjugation)
            switch Relevance(of: pool, droppedForSession: []) {
            case .parseCard:     #expect(dumped.plan.quizType == .identify, "\(dumped.name)")
            case .questionKinds: #expect(dumped.plan.quizType != .identify, "\(dumped.name)")
            }
        }
    }
}
