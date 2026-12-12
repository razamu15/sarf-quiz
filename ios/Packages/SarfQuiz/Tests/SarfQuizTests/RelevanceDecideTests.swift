// Relevance decided from a pool: which parse rows or kinds are live, which retire and why, and what stops it.
//
// The sentences are web-prototype/js/quiz/relevance.js's and parse-axes.js's. The walked plans' verdicts are theirs too,
// from a scratch run of wordPool() and relevance().

import SarfCore
import Testing
@testable import SarfQuiz

/// Sound verbs in forms I, II and X, past and present, marfūʿ, in `voices`.
///
/// Used by: the tests below.
private func soundVerbsPlan(_ quizType: QuizType, voices: Set<Voice> = [.malum], forms: Set<VerbForm> = [.i, .ii, .x])
    -> QuizPlan {
    QuizPlan(quizType: quizType, tenses: [.madi, .mudari], voices: voices, moods: [.raf], forms: forms,
             verbTypes: [.salim], derivedNounTypes: Set(DerivedNounType.allCases), length: .fixed(10))
}

/// The pool the walk makes for `plan`. Used by: the tests below.
private func walkedPool(_ plan: QuizPlan) throws -> WordPool {
    WordPool(plan: plan, lexicon: try LexiconService.load(), conjugation: try ConjugationService.load())
}

/// A pool made by hand: a plan of `quizType` holding `contents`, which the walk
/// may never make.
///
/// Used by: the tests below, the exit tests included.
private func handMadePool(_ quizType: QuizType, holding contents: PoolContents) throws -> WordPool {
    WordPool(plan: soundVerbsPlan(quizType), candidates: [], contents: contents,
             conjugation: try ConjugationService.load())
}

/// Chart cells where every fact takes one value: nothing to tell apart.
///
/// Used by: the tests below.
private let cellsAllAlike = PoolContents.chartCells(ChartCellSummary(
    count: 5, forms: [.i], tenses: [.mudari], moods: [.raf], voices: [.malum], pronounSlots: [.p3ms]))

/// Derived nouns where every fact takes one value.
///
/// Used by: the tests below.
private let nounsAllAlike = PoolContents.derivedNouns(DerivedNounSummary(
    count: 3, derivedNounTypes: [.ismFail], forms: [.i]))

/// The parse row for `axis`, from the registry. Used by: the tests below.
private func axisRule(_ axis: ParseAxis) throws -> ParseAxisRule {
    try #require(ParseAxisRule.all.first { $0.axis == axis })
}

/// The kind for `category`, from the registry. Used by: the tests below.
private func questionRule(_ category: QuestionCategory) throws -> QuestionRule {
    try #require(QuestionRule.all.first { $0.category == category })
}

/// A row or kind retired by the pool, with its rule's sentence. Used by: the tests below.
private func retiredByPool(_ category: JudgementCategory, _ sentence: String) -> RetiredRule {
    RetiredRule(judgementCategory: category, reason: .fewerThanTwoAnswers(sentence))
}

@Suite("Relevance decided from a pool")
struct RelevanceDecideTests {
    /// Practice's first-open plan, parsed: Form, Tense and the doer vary; every
    /// cell is marfūʿ and maʿlūm, so Iʿrāb and Voice retire, each with its sentence.
    @Test func theFirstOpenPlanAsksFormTenseAndTheDoer() throws {
        let relevance = Relevance(of: try walkedPool(soundVerbsPlan(.identify)), droppedForSession: [])
        #expect(relevance == .parseCard(
            live: [try axisRule(.form), try axisRule(.tense), try axisRule(.doer)],
            retired: [
                retiredByPool(.mood, "iʿrāb needs the muḍāriʿ in more than one state"),
                retiredByPool(.voice, "only one voice reachable"),
            ]))
    }

    /// A pool whose every fact takes one value retires all five rows, in card
    /// order, each with its own sentence.
    @Test func aPoolWithNothingToTellApartRetiresEveryRow() throws {
        let relevance = Relevance(of: try handMadePool(.identify, holding: cellsAllAlike), droppedForSession: [])
        #expect(relevance == .parseCard(live: [], retired: [
            retiredByPool(.form, "only one form selected"),
            retiredByPool(.tense, "only one tense selected"),
            retiredByPool(.mood, "iʿrāb needs the muḍāriʿ in more than one state"),
            retiredByPool(.voice, "only one voice reachable"),
            retiredByPool(.doer, "only one pronoun reachable"),
        ]))
    }

    /// Any other session reads only its own quiz type's kinds: a derived-noun
    /// session never lists Write the word.
    @Test func anotherSessionReadsOnlyItsOwnKinds() throws {
        let derived = Relevance(of: try walkedPool(soundVerbsPlan(.derived)), droppedForSession: [])
        #expect(derived == .questionKinds(
            live: [try questionRule(.derivedPick), try questionRule(.derivedKind), try questionRule(.derivedForm)],
            retired: []))
        let produce = Relevance(of: try walkedPool(soundVerbsPlan(.produce)), droppedForSession: [])
        #expect(produce == .questionKinds(live: [try questionRule(.produce)], retired: []))
        let fromMeaning = Relevance(of: try walkedPool(soundVerbsPlan(.fromMeaning)), droppedForSession: [])
        #expect(fromMeaning == .questionKinds(live: [try questionRule(.fromMeaning)], retired: []))
    }

    /// One form ticked: which form a derived noun is from has one answer, so
    /// that kind retires and the other two stay.
    @Test func oneFormRetiresWhichFormItIsFrom() throws {
        let relevance = Relevance(of: try walkedPool(soundVerbsPlan(.derived, forms: [.i])), droppedForSession: [])
        #expect(relevance == .questionKinds(
            live: [try questionRule(.derivedPick), try questionRule(.derivedKind)],
            retired: [retiredByPool(.derivedForm, "only one form selected")]))
    }

    /// Derived nouns of one kind and one form retire which kind and which form, each
    /// with its own sentence; picking the derivative stays live.
    @Test func nounsWithNothingToTellApartRetireKindAndForm() throws {
        let relevance = Relevance(of: try handMadePool(.derived, holding: nounsAllAlike), droppedForSession: [])
        #expect(relevance == .questionKinds(live: [try questionRule(.derivedPick)], retired: [
            retiredByPool(.derivedKind, "only one kind of derivative in scope"),
            retiredByPool(.derivedForm, "only one form selected"),
        ]))
    }

    /// Writing a word and picking it from its meaning are live in any pool, even
    /// one with nothing in it.
    @Test func writingAndMeaningAreLiveInAnyPool() throws {
        let empty = PoolContents.chartCells(ChartCellSummary(
            count: 0, forms: [], tenses: [], moods: [], voices: [], pronounSlots: []))
        #expect(Relevance(of: try handMadePool(.produce, holding: empty), droppedForSession: [])
            == .questionKinds(live: [try questionRule(.produce)], retired: []))
        #expect(Relevance(of: try handMadePool(.fromMeaning, holding: cellsAllAlike), droppedForSession: [])
            == .questionKinds(live: [try questionRule(.fromMeaning)], retired: []))
    }

    /// A row the run dropped is retired for the session's reason, in its card
    /// place among the rows the pool retires.
    @Test func aRowDroppedForTheSessionIsRetiredInCardOrder() throws {
        let withMajhul = try walkedPool(soundVerbsPlan(.identify, voices: [.malum, .majhul]))
        #expect(Relevance(of: withMajhul, droppedForSession: []).liveCategories == [.form, .tense, .voice, .doer])

        #expect(Relevance(of: withMajhul, droppedForSession: [.voice]) == .parseCard(
            live: [try axisRule(.form), try axisRule(.tense), try axisRule(.doer)],
            retired: [
                retiredByPool(.mood, "iʿrāb needs the muḍāriʿ in more than one state"),
                RetiredRule(judgementCategory: .voice, reason: .noWordFitsEveryRow),
            ]))
        #expect(Relevance(of: withMajhul, droppedForSession: [.form, .doer]) == .parseCard(
            live: [try axisRule(.tense), try axisRule(.voice)],
            retired: [
                RetiredRule(judgementCategory: .form, reason: .noWordFitsEveryRow),
                retiredByPool(.mood, "iʿrāb needs the muḍāriʿ in more than one state"),
                RetiredRule(judgementCategory: .doer, reason: .noWordFitsEveryRow),
            ]))
    }

    // The iOS simulator has no exit tests, so these run only under `swift test` on the Mac.
    #if os(macOS)
    /// A kind that counts a fact its pool doesn't hold is a mistake in the
    /// registry: it stops instead of reading as a pool with nothing to ask.
    @Test func aKindCountingAFactItsPoolLacksStops() async {
        let result = await #expect(processExitsWith: .failure, observing: [\.standardErrorContent]) {
            let wrongRow = QuestionRule(
                category: .derivedKind, liveRule: .whileChartCellsVary(.tenses, reason: "only one tense selected"))
            let nouns = PoolContents.derivedNouns(DerivedNounSummary(
                count: 3, derivedNounTypes: [.ismFail, .masdar], forms: [.i, .ii]))
            _ = Relevance(of: try handMadePool(.derived, holding: nouns), droppedForSession: [],
                          parseAxisRules: ParseAxisRule.all, questionRules: [wrongRow])
        }
        let standardError = String(decoding: result?.standardErrorContent ?? [], as: UTF8.self)
        #expect(standardError.contains("a rule counting the chart cells' tenses was asked of a pool of derived nouns"))
    }

    /// The same for a parse row that counts derived nouns.
    @Test func aRowCountingAFactItsPoolLacksStops() async {
        let result = await #expect(processExitsWith: .failure, observing: [\.standardErrorContent]) {
            let wrongRow = ParseAxisRule(
                axis: .form, selectionRule: .one,
                liveRule: .whileDerivedNounsVary(.forms, reason: "only one form selected"), drawRequirement: nil)
            let cells = PoolContents.chartCells(ChartCellSummary(
                count: 2, forms: [.i, .ii], tenses: [.madi], moods: [], voices: [.malum], pronounSlots: [.p3ms]))
            _ = Relevance(of: try handMadePool(.identify, holding: cells), droppedForSession: [],
                          parseAxisRules: [wrongRow], questionRules: QuestionRule.all)
        }
        let standardError = String(decoding: result?.standardErrorContent ?? [], as: UTF8.self)
        #expect(standardError.contains("a rule counting the derived nouns' forms was asked of a pool of chart cells"))
    }

    /// A parse plan whose pool holds derived nouns stops, naming the plan.
    @Test func aParsePlanHoldingDerivedNounsStops() async {
        let result = await #expect(processExitsWith: .failure, observing: [\.standardErrorContent]) {
            let nouns = PoolContents.derivedNouns(DerivedNounSummary(
                count: 3, derivedNounTypes: [.ismFail, .masdar], forms: [.i, .ii]))
            _ = Relevance(of: try handMadePool(.identify, holding: nouns), droppedForSession: [])
        }
        let standardError = String(decoding: result?.standardErrorContent ?? [], as: UTF8.self)
        #expect(standardError.contains("the pool holds derived nouns, but its plan's quiz type is identify"))
    }

    /// A produce plan holding derived nouns stops too, though Write the word is
    /// always live and counts nothing that would stop it.
    @Test func aProducePlanHoldingDerivedNounsStops() async {
        let result = await #expect(processExitsWith: .failure, observing: [\.standardErrorContent]) {
            let nouns = PoolContents.derivedNouns(DerivedNounSummary(
                count: 3, derivedNounTypes: [.ismFail, .masdar], forms: [.i, .ii]))
            _ = Relevance(of: try handMadePool(.produce, holding: nouns), droppedForSession: [])
        }
        let standardError = String(decoding: result?.standardErrorContent ?? [], as: UTF8.self)
        #expect(standardError.contains("the pool holds derived nouns, but its plan's quiz type is produce"))
    }

    /// And a from-meaning plan holding derived nouns.
    @Test func aFromMeaningPlanHoldingDerivedNounsStops() async {
        let result = await #expect(processExitsWith: .failure, observing: [\.standardErrorContent]) {
            let nouns = PoolContents.derivedNouns(DerivedNounSummary(
                count: 3, derivedNounTypes: [.ismFail, .masdar], forms: [.i, .ii]))
            _ = Relevance(of: try handMadePool(.fromMeaning, holding: nouns), droppedForSession: [])
        }
        let standardError = String(decoding: result?.standardErrorContent ?? [], as: UTF8.self)
        #expect(standardError.contains("the pool holds derived nouns, but its plan's quiz type is fromMeaning"))
    }

    /// A derived-noun plan whose pool holds chart cells stops.
    @Test func aDerivedPlanHoldingChartCellsStops() async {
        let result = await #expect(processExitsWith: .failure, observing: [\.standardErrorContent]) {
            let cells = PoolContents.chartCells(ChartCellSummary(
                count: 2, forms: [.i, .ii], tenses: [.madi], moods: [], voices: [.malum], pronounSlots: [.p3ms]))
            _ = Relevance(of: try handMadePool(.derived, holding: cells), droppedForSession: [])
        }
        let standardError = String(decoding: result?.standardErrorContent ?? [], as: UTF8.self)
        #expect(standardError.contains("the pool holds chart cells, but its plan's quiz type is derived"))
    }

    /// The run drops only a row the card asks. Dropping Voice where every cell is
    /// maʿlūm stops.
    @Test func droppingARowThePoolNeverAsksStops() async {
        let result = await #expect(processExitsWith: .failure, observing: [\.standardErrorContent]) {
            let cells = PoolContents.chartCells(ChartCellSummary(
                count: 2, forms: [.i, .ii], tenses: [.madi], moods: [], voices: [.malum], pronounSlots: [.p3ms, .p3fs]))
            _ = Relevance(of: try handMadePool(.identify, holding: cells), droppedForSession: [.voice])
        }
        let standardError = String(decoding: result?.standardErrorContent ?? [], as: UTF8.self)
        #expect(standardError.contains("the voice row was dropped for the session, but the pool never asks it"))
    }

    /// Only a parse card has rows, so dropping one from a produce session stops.
    @Test func droppingARowFromAnotherSessionStops() async {
        let result = await #expect(processExitsWith: .failure, observing: [\.standardErrorContent]) {
            let cells = PoolContents.chartCells(ChartCellSummary(
                count: 2, forms: [.i, .ii], tenses: [.madi], moods: [], voices: [.malum, .majhul],
                pronounSlots: [.p3ms, .p3fs]))
            _ = Relevance(of: try handMadePool(.produce, holding: cells), droppedForSession: [.voice])
        }
        let standardError = String(decoding: result?.standardErrorContent ?? [], as: UTF8.self)
        #expect(standardError.contains("rows were dropped from a produce session, which has no parse card"))
    }
    #endif
}
