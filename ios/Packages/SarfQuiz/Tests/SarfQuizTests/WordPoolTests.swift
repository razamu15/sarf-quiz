// A pool as the walk will hand it out: its plan, its verbs, what it holds, its service and how many words.

import SarfCore
import Testing
@testable import SarfQuiz

/// Practice's first-open plan: sound verbs in forms I, II and X, past and
/// present active marfūʿ, parsed.
///
/// Used by: the pools below.
private let firstOpenPlan = QuizPlan(
    quizType: .identify, tenses: [.madi, .mudari], voices: [.malum], moods: [.raf],
    forms: [.i, .ii, .x], verbTypes: [.salim], derivedNounTypes: Set(DerivedNounType.allCases), length: .fixed(10))

/// What `word-pool.js` finds for that plan, typed out.
///
/// Used by: the chart-cell tests below.
private let firstOpenCells = ChartCellSummary(
    count: 1400, forms: [.i, .ii, .x], tenses: [.madi, .mudari], moods: [.raf], voices: [.malum],
    pronounSlots: Set(PronounSlot.allCases))

/// What `word-pool.js` finds for the same verbs asked as derived nouns, typed out.
///
/// Used by: the derived-noun tests below.
private let firstOpenNouns = DerivedNounSummary(
    count: 141, derivedNounTypes: [.ismFail, .ismMaful, .masdar], forms: [.i, .ii, .x])

/// A pool made by hand from the real lexicon and service, holding `contents`.
///
/// Used by: the tests below.
private func pool(_ plan: QuizPlan, holding contents: PoolContents) throws -> WordPool {
    WordPool(
        plan: plan,
        candidates: try LexiconService.load().candidates(types: plan.verbTypes, forms: plan.forms),
        contents: contents,
        conjugation: try ConjugationService.load())
}

@Suite("Word pools")
struct WordPoolTests {
    @Test func aPoolKeepsWhatItWasMadeWith() throws {
        let made = try pool(firstOpenPlan, holding: .chartCells(firstOpenCells))
        #expect(made.plan == firstOpenPlan)
        #expect(made.candidates == (try LexiconService.load().candidates(types: [.salim], forms: [.i, .ii, .x])))
        #expect(made.contents == .chartCells(firstOpenCells))
    }

    /// The verbs come in lexicon order, as the doc comment's example has them.
    @Test func itsVerbsAreInLexiconOrder() throws {
        let made = try pool(firstOpenPlan, holding: .chartCells(firstOpenCells))
        #expect(made.candidates.count == 50)
        #expect(made.candidates.prefix(4).map(\.root.key) == ["كتب", "كتب", "كتب", "نصر"])
        #expect(made.candidates.prefix(4).map(\.form) == [.i, .ii, .x, .i])
    }

    /// The pool keeps the service its words came from, so a builder can write
    /// another cell of the drawn verb: تَنْصُرُ, نصر in Form I, present, she.
    @Test func aPoolKeepsTheServiceItsWordsCameFrom() throws {
        let made = try pool(firstOpenPlan, holding: .chartCells(firstOpenCells))
        let nasara = try #require(try LexiconService.load().root(forKey: "نصر"), "نصر is not in the lexicon")
        let present = ConjugationSpec(root: nasara, form: .i, shape: .mudariMalumRaf)
        #expect(made.conjugation.conjugate(present, slot: .p3fs) == "تَنْصُرُ")
    }

    /// A pool draws from the plan's charts, never a list of its own.
    @Test func itsChartsAreItsPlans() throws {
        let made = try pool(firstOpenPlan, holding: .chartCells(firstOpenCells))
        #expect(made.charts == firstOpenPlan.charts)
        #expect(made.charts == [.madiMalum, .mudariMalumRaf])
    }

    /// A parse, write or meaning pool counts its real chart cells.
    @Test func aChartCellPoolCountsItsCells() throws {
        #expect(try pool(firstOpenPlan, holding: .chartCells(firstOpenCells)).wordCount == 1400)
    }

    /// A derived-noun pool counts its nouns.
    @Test func aDerivedNounPoolCountsItsNouns() throws {
        let derived = QuizPlan(
            quizType: .derived, tenses: [.madi, .mudari], voices: [.malum], moods: [.raf],
            forms: [.i, .ii, .x], verbTypes: [.salim], derivedNounTypes: Set(DerivedNounType.allCases), length: .fixed(10))
        #expect(try pool(derived, holding: .derivedNouns(firstOpenNouns)).wordCount == 141)
    }
}
