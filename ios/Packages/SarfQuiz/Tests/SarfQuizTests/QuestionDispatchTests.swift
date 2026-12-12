// Dispatch asks the parse builder with every live row, or one live kind's own builder, and decides nothing itself.

import SarfCore
import Testing
@testable import SarfQuiz

/// The parse rows of the registry with these axes, in card order.
///
/// Used by: the tests below that hand dispatch a relevance written out.
private func registryRows(_ axes: Set<ParseAxis>) -> [ParseAxisRule] {
    ParseAxisRule.all.filter { axes.contains($0.axis) }
}

/// The question rule of this kind, from the registry.
///
/// Used by: the tests below that hand dispatch a relevance written out.
private func questionRule(_ category: QuestionCategory) throws -> QuestionRule {
    try #require(QuestionRule.all.first { $0.category == category }, "no question rule for \(category)")
}

@Suite("Dispatch")
struct QuestionDispatchTests {
    /// A parse session's card asks every row relevance says is live, in card order, each by its rule.
    @Test func aParseCardAsksEveryLiveRowInCardOrder() throws {
        let pools = try [
            RunPools.walked(QuizRunSamples.firstOpenPlan),
            RunPools.walked(QuizPlan(quizType: .identify, tenses: [.madi, .mudari, .amr], voices: [.malum, .majhul],
                                     moods: [.raf, .nasb, .jazm], forms: [.i, .ii, .x], verbTypes: [.salim],
                                     derivedNounTypes: Set(DerivedNounType.allCases), length: .fixed(10))),
        ]
        for pool in pools {
            let relevance = Relevance(of: pool, droppedForSession: [])
            guard case .parseCard(let live, _) = relevance else {
                Issue.record("a parse plan's relevance is not a parse card")
                return
            }
            var random = SeededRandomSource(seed: 3)
            for _ in 0..<20 {
                let question = try #require(QuestionDispatch.question(from: pool, asking: relevance, using: &random))
                guard case .parse(let rows) = question.response else {
                    Issue.record("a parse session asked a \(question.category) question")
                    return
                }
                #expect(question.category == .parse)
                #expect(rows.map(\.axis) == live.map(\.axis))
                #expect(rows.map(\.selectionRule) == live.map(\.selectionRule))
            }
        }
    }

    /// Dispatch asks the rows it is handed and works out none itself, so a row the session dropped stays off.
    @Test func aParseCardAsksTheRowsItIsHanded() throws {
        let pool = try RunPools.walked(QuizRunSamples.firstOpenPlan)
        var random = SeededRandomSource(seed: 5)
        let question = try #require(QuestionDispatch.question(
            from: pool, asking: .parseCard(live: registryRows([.form, .tense]), retired: []), using: &random))
        guard case .parse(let rows) = question.response else {
            Issue.record("not a parse card")
            return
        }
        #expect(rows.map(\.axis) == [.form, .tense])
    }

    /// A parse session with no live row asks nothing: the parse builder is never asked for an empty card.
    @Test func aParseCardWithNoLiveRowIsNothing() throws {
        let pool = try RunPools.walked(QuizRunSamples.firstOpenPlan)
        var random = SeededRandomSource(seed: 5)
        #expect(QuestionDispatch.question(from: pool, asking: .parseCard(live: [], retired: []), using: &random) == nil)
    }

    /// Each kind of question is made by its own builder.
    @Test(arguments: [
        (QuestionCategory.produce, QuizType.produce), (.fromMeaning, .fromMeaning),
        (.derivedPick, .derived), (.derivedKind, .derived), (.derivedForm, .derived),
    ])
    func eachKindIsMadeByItsOwnBuilder(category: QuestionCategory, quizType: QuizType) throws {
        let pool = try RunPools.walked(RunPools.firstOpenPlan(quizType, length: .fixed(10)))
        let relevance = Relevance.questionKinds(live: [try questionRule(category)], retired: [])
        var random = SeededRandomSource(seed: 11)
        let questions = (0..<10).compactMap { _ in
            QuestionDispatch.question(from: pool, asking: relevance, using: &random)
        }
        #expect(!questions.isEmpty)
        #expect(questions.allSatisfy { $0.category == category })
    }

    /// A session mixing kinds asks only live ones, and over many draws every one of them.
    @Test func aMixedSessionAsksEveryLiveKindAndNoOther() throws {
        let pool = try RunPools.walked(RunPools.firstOpenPlan(.derived, length: .fixed(10)))
        let relevance = Relevance(of: pool, droppedForSession: [])
        guard case .questionKinds(let live, _) = relevance else {
            Issue.record("a derived plan's relevance is not kinds of question")
            return
        }
        #expect(Set(live.map(\.category)) == [.derivedPick, .derivedKind, .derivedForm])
        let narrowed = Relevance.questionKinds(live: [try questionRule(.derivedKind), try questionRule(.derivedForm)],
                                               retired: [])
        var random = SeededRandomSource(seed: 13)
        var asked: Set<QuestionCategory> = []
        var askedNarrowed: Set<QuestionCategory> = []
        for _ in 0..<60 {
            if let question = QuestionDispatch.question(from: pool, asking: relevance, using: &random) {
                asked.insert(question.category)
            }
            if let question = QuestionDispatch.question(from: pool, asking: narrowed, using: &random) {
                askedNarrowed.insert(question.category)
            }
        }
        #expect(asked == Set(live.map(\.category)))
        #expect(askedNarrowed == [.derivedKind, .derivedForm])
    }

    /// A session with no live kind asks nothing.
    @Test func noLiveKindIsNothing() throws {
        let pool = try RunPools.walked(RunPools.firstOpenPlan(.produce, length: .fixed(10)))
        var random = SeededRandomSource(seed: 5)
        #expect(QuestionDispatch.question(from: pool, asking: .questionKinds(live: [], retired: []), using: &random)
                == nil)
    }

    /// A builder that finds no word makes nothing, and dispatch hands its nil on.
    @Test(arguments: [QuizType.identify, .produce, .fromMeaning, .derived])
    func aBuilderThatFindsNoWordIsNothing(quizType: QuizType) throws {
        let pool = try RunPools.empty(quizType, length: .fixed(10))
        let relevance = Relevance(of: pool, droppedForSession: [])
        #expect(!relevance.liveCategories.isEmpty)
        var random = SeededRandomSource(seed: 5)
        #expect(QuestionDispatch.question(from: pool, asking: relevance, using: &random) == nil)
    }
}
