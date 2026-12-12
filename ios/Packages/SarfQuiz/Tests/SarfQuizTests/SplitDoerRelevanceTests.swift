// Which rows a pool asks when the doer is asked by gender, person and number: each live while the pool's slots vary in it.

import SarfCore
import Testing
@testable import SarfQuiz

private typealias Samples = SplitDoerSamples

/// A pool of one Form I sound verb whose cells hold these slots.
///
/// Used by: the hand-made pools below.
private func poolHolding(_ slots: Set<PronounSlot>) throws -> WordPool {
    let walked = try Samples.pool(Samples.firstOpen)
    return WordPool(
        plan: Samples.firstOpen, candidates: walked.candidates,
        contents: .chartCells(ChartCellSummary(count: slots.count, forms: [.i, .ii], tenses: [.madi, .mudari],
                                               moods: [.raf], voices: [.malum], pronounSlots: slots)),
        conjugation: walked.conjugation)
}

/// The live axes and the retired ones with their reasons.
///
/// Used by: the tests below.
private func asked(_ pool: WordPool, _ style: DoerQuestionStyle) throws
    -> (live: [ParseAxis], retired: [JudgementCategory: RetirementReason]) {
    guard case .parseCard(let live, let retired) = Relevance(of: pool, droppedForSession: [],
                                                             doerQuestionStyle: style) else {
        Issue.record("a parse pool asks a parse card")
        throw SplitDoerSampleError.notAParsePool
    }
    return (live.map(\.axis), Dictionary(uniqueKeysWithValues: retired.map { ($0.judgementCategory, $0.reason) }))
}

@Suite("Relevance with the doer split")
struct SplitDoerRelevanceTests {
    /// The two cards, row by row: the doer row, or the three in its place.
    @Test func eachStyleReadsItsOwnRows() {
        #expect(ParseAxisRule.rows(for: .pronoun).map(\.axis) == [.form, .tense, .mood, .voice, .doer])
        #expect(ParseAxisRule.rows(for: .genderPersonNumber).map(\.axis)
            == [.form, .tense, .mood, .voice, .gender, .person, .number])
        #expect(ParseAxisRule.rows(for: .pronoun) == ParseAxisRule.all)
        #expect(ParseAxisRule.rows(for: .genderPersonNumber) == ParseAxisRule.allSplittingTheDoer)
    }

    /// The four rows the two cards share are the same rules.
    @Test func theSharedRowsAreTheSameRules() {
        #expect(Array(ParseAxisRule.all.prefix(4)) == Array(ParseAxisRule.allSplittingTheDoer.prefix(4)))
    }

    /// Many picks each, live on their own fact of the slots, nothing asked of the draw.
    @Test func theThreeRowsRules() {
        let split = Array(ParseAxisRule.allSplittingTheDoer.suffix(3))
        #expect(split.map(\.selectionRule) == [.many, .many, .many])
        #expect(split.map(\.liveRule) == [
            .whileChartCellsVary(.pronounGenders, reason: "only one gender reachable"),
            .whileChartCellsVary(.pronounPersons, reason: "only one person reachable"),
            .whileChartCellsVary(.pronounNumbers, reason: "only one number reachable"),
        ])
        #expect(split.map(\.drawRequirement) == [nil, nil, nil])
        #expect(split.map(\.judgementCategory) == [.gender, .person, .number])
    }

    /// Practice's first open: the three replace the doer, and the rest is as the pronoun card has it.
    @Test func theFirstOpenPoolAsksAllThree() throws {
        let pool = try Samples.pool(Samples.firstOpen)
        let split = try asked(pool, .genderPersonNumber)
        let pronoun = try asked(pool, .pronoun)
        #expect(pronoun.live == [.form, .tense, .doer])
        #expect(split.live == [.form, .tense, .gender, .person, .number])
        #expect(split.retired == pronoun.retired)
    }

    /// A command-only pool is all 2nd person, so Person retires, and says why.
    @Test func aCommandOnlyPoolRetiresPerson() throws {
        let pool = try Samples.pool(Samples.commandOnly)
        let split = try asked(pool, .genderPersonNumber)
        #expect(split.live == [.form, .gender, .number])
        #expect(split.retired[.person] == .fewerThanTwoAnswers("only one person reachable"))
        #expect(try asked(pool, .pronoun).live == [.form, .doer])
    }

    /// One slot: every way of asking the doer retires, each with its own reason.
    @Test func aPoolOfOneSlotRetiresAllThree() throws {
        let split = try asked(try poolHolding([.p3ms]), .genderPersonNumber)
        #expect(split.retired[.gender] == .fewerThanTwoAnswers("only one gender reachable"))
        #expect(split.retired[.person] == .fewerThanTwoAnswers("only one person reachable"))
        #expect(split.retired[.number] == .fewerThanTwoAnswers("only one number reachable"))
        #expect(try asked(try poolHolding([.p3ms]), .pronoun).retired[.doer]
            == .fewerThanTwoAnswers("only one pronoun reachable"))
    }

    /// أَنَا and نَحْنُ alone: one gender, the common, and one person; two numbers.
    @Test func theFirstPersonAloneAsksOnlyNumber() throws {
        let split = try asked(try poolHolding([.p1s, .p1p]), .genderPersonNumber)
        #expect(split.live.filter { [.gender, .person, .number].contains($0) } == [.number])
    }

    /// هُوَ beside أَنَا still asks Gender: one takes masculine, the other both.
    @Test func theCommonGenderCountsAsAGender() throws {
        let split = try asked(try poolHolding([.p3ms, .p1s]), .genderPersonNumber)
        #expect(split.live.contains(.gender))
    }

    /// A pool whose slots differ asks the doer one way or the other, so both
    /// cards ask something, and the count is the same.
    @Test func bothCardsAskSomethingOfTheSamePools() throws {
        let slotSets: [Set<PronounSlot>] = [[.p3ms], [.p3ms, .p3fs], [.p1s, .p1p], [.p2md, .p2fd], [.p3ms, .p1s],
                                           Set(PronounSlot.allCases), Set(Tense.amr.slots)]
        for slots in slotSets {
            let pronoun = try asked(try poolHolding(slots), .pronoun)
            let split = try asked(try poolHolding(slots), .genderPersonNumber)
            let asksTheDoer = pronoun.live.contains(.doer)
            let asksASplitRow = split.live.contains { [.gender, .person, .number].contains($0) }
            #expect(asksTheDoer == asksASplitRow, "\(slots.map(\.rawValue).sorted())")
        }
    }

    /// Any other quiz type asks the same kinds whichever way a card would ask the doer.
    @Test func anotherQuizTypeIgnoresTheStyle() throws {
        for quizType in [QuizType.produce, .fromMeaning, .derived] {
            let plan = QuizPlan(quizType: quizType, tenses: [.madi, .mudari], voices: [.malum], moods: [.raf],
                                forms: [.i, .ii, .x], verbTypes: [.salim], derivedNounTypes: Set(DerivedNounType.allCases), length: .fixed(10))
            let pool = try Samples.pool(plan)
            #expect(Relevance(of: pool, droppedForSession: [], doerQuestionStyle: .pronoun)
                == Relevance(of: pool, droppedForSession: [], doerQuestionStyle: .genderPersonNumber), "\(quizType)")
        }
    }

    /// The three facts are read off the slots: the command's are all second person.
    @Test func thePoolsGendersPersonsAndNumbers() throws {
        guard case .chartCells(let cells) = try Samples.pool(Samples.commandOnly).contents else {
            Issue.record("a parse pool holds chart cells"); return
        }
        #expect(cells.pronounPersons == [.second])
        #expect(cells.pronounGenders == [.masculine, .feminine])
        #expect(cells.pronounNumbers == [.singular, .dual, .plural])
        guard case .chartCells(let all) = try Samples.pool(Samples.firstOpen).contents else {
            Issue.record("a parse pool holds chart cells"); return
        }
        #expect(all.pronounGenders == Set(PronounGender.allCases))
        #expect(all.pronounNumbers == Set(PronounNumber.allCases))
    }
}
