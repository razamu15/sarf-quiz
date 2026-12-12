// A counter's counts: each standard plan's is the JS's, a recount gives what a count gives, and a recount replaced before it starts gives nothing.
//
// The standard plans' counts are Fixtures/plan-pools.json's, as web-prototype/tools/dump-pool.mjs writes them.

import Foundation
import SarfCore
import Testing
@testable import SarfQuiz

/// Practice's first-open plan: sound verbs in forms I, II and X, past and
/// present active marfūʿ, parsed, in `length`.
///
/// Used by: the tests below.
private func firstOpenPlan(length: QuizPlan.Length = .fixed(10)) -> QuizPlan {
    QuizPlan(quizType: .identify, tenses: [.madi, .mudari], voices: [.malum], moods: [.raf],
             forms: [.i, .ii, .x], verbTypes: [.salim], derivedNounTypes: Set(DerivedNounType.allCases), length: length)
}

@Suite("Counting a setup")
struct SetupCounterCountTests {
    /// plan-pools.json, the fields these tests read. Used by: the tests below.
    private struct Dump: Decodable {
        let pools: [DumpedPool]
    }

    /// One standard plan as one quiz type, and what the JS counts for it, under
    /// the JS's own names. Used by: Dump.
    private struct DumpedPool: Decodable {
        let name: String
        let plan: DumpedPlan
        let live: [String]
        let dead: [DumpedRetiredRow]
        let possibleQuestions: Int
    }

    /// One retired row or kind, with its sentence. Used by: DumpedPool.
    private struct DumpedRetiredRow: Decodable, Equatable {
        let id: String
        let reason: String
    }

    private let dump: Dump
    private let counter: SetupCounter

    init() throws {
        dump = try JSONDecoder().decode(Dump.self, from: try Fixture.data(named: "plan-pools.json"))
        counter = SetupCounter(lexicon: try LexiconService.load(), conjugation: try ConjugationService.load())
    }

    /// The six standard plans, as all four quiz types, count as the JS does:
    /// what is live, what is retired with its sentence, and how many, in the
    /// unit the setup bar names.
    @Test func eachStandardPlanCountsAsTheJSDoes() {
        #expect(dump.pools.count == 24)
        for dumped in dump.pools {
            let label = Comment(rawValue: "\(dumped.name), \(dumped.plan.quizType)")
            let counted = counter.count(dumped.plan.quizPlan)
            #expect(counted.relevance.liveCategories.map(\.rawValue) == dumped.live, label)

            // Practice drops no row, so every reason is the pool's sentence; any other is nil, and fails.
            let retired = counted.relevance.retired.map { retiredRule -> DumpedRetiredRow? in
                guard case .fewerThanTwoAnswers(let sentence) = retiredRule.reason else { return nil }
                return DumpedRetiredRow(id: retiredRule.judgementCategory.rawValue, reason: sentence)
            }
            #expect(retired == dumped.dead.map(Optional.some), label)

            // A parse session counts words; the JS gives only the number.
            switch dumped.plan.quizType {
            case .identify:
                #expect(counted.questionCount == .words(dumped.possibleQuestions), label)
            case .produce, .derived, .fromMeaning:
                #expect(counted.questionCount == .questions(dumped.possibleQuestions), label)
            }
        }
    }

    /// A count's pool is the walk of the plan asked: as many words as the JS
    /// finds, and the plan itself.
    @Test func aCountsPoolIsThePlansWalk() throws {
        let firstOpen = try #require(dump.pools.first { $0.name == "first open" && $0.plan.quizType == .identify })
        let counted = counter.count(firstOpen.plan.quizPlan)
        #expect(counted.pool.wordCount == 1400)
        #expect(counted.pool.candidates.count == 50)
        #expect(counted.plan == firstOpen.plan.quizPlan)
    }

    /// A count's plan is the plan asked, its length included, so Start runs the
    /// length the student picked: ten, twenty, or endless.
    @Test(arguments: [QuizPlan.Length.fixed(10), .fixed(20), .endless])
    func aCountsPlanIsThePlanAsked(length: QuizPlan.Length) {
        let counted = counter.count(firstOpenPlan(length: length))
        #expect(counted.plan == firstOpenPlan(length: length))
        #expect(counted.plan.length == length)
        // The length changes nothing about the pool.
        #expect(counted.questionCount == .words(1400))
    }

    /// A recount gives what a count gives: the same plan, words, verdicts and
    /// number, for every standard plan and quiz type.
    @Test func aRecountGivesWhatACountGives() async throws {
        for dumped in dump.pools {
            let label = Comment(rawValue: "\(dumped.name), \(dumped.plan.quizType)")
            let counted = counter.count(dumped.plan.quizPlan)
            let recounted = try await counter.recount(dumped.plan.quizPlan)
            #expect(recounted.plan == counted.plan, label)
            #expect(recounted.pool.candidates == counted.pool.candidates, label)
            #expect(recounted.pool.contents == counted.pool.contents, label)
            #expect(recounted.relevance == counted.relevance, label)
            #expect(recounted.questionCount == counted.questionCount, label)
        }
    }

    /// A recount's plan keeps its length too.
    @Test func aRecountsPlanIsThePlanAsked() async throws {
        let recounted = try await counter.recount(firstOpenPlan(length: .endless))
        #expect(recounted.plan == firstOpenPlan(length: .endless))
        #expect(recounted.plan.length == .endless)
    }

    /// A recount that a newer change replaced before it began throws, and gives
    /// no count. The test's task cancels itself, then asks.
    @Test func aRecountCancelledBeforeItStartsThrows() async {
        let counter = counter
        // A `Task` can't take a body with a typed throw, so this one says `throws`.
        let replaced = Task { () async throws -> CountedSetup in
            withUnsafeCurrentTask { $0?.cancel() }
            return try await counter.recount(firstOpenPlan())
        }
        let result = await replaced.result
        #expect(throws: CancellationError.self) { try result.get() }
    }
}
