// What a pool is worth asking, as the setup bar reads it: the same shape for a parse card and for the other kinds.
//
// The samples are word-pool.js and relevance.js's answers for sound verbs in forms I, II and X.

import Testing
@testable import SarfQuiz

/// The parse rule for `axis`, from the registry.
///
/// Used by: the samples below.
private func axisRule(_ axis: ParseAxis) throws -> ParseAxisRule {
    try #require(ParseAxisRule.all.first { $0.axis == axis })
}

/// The rule for `category`, from the registry.
///
/// Used by: the samples below.
private func questionRule(_ category: QuestionCategory) throws -> QuestionRule {
    try #require(QuestionRule.all.first { $0.category == category })
}

/// Practice's first-open plan, parsed: two rows retired.
///
/// Used by: the tests below.
private func firstOpenParse() throws -> Relevance {
    .parseCard(
        live: [try axisRule(.form), try axisRule(.tense), try axisRule(.doer)],
        retired: [
            RetiredRule(
                judgementCategory: .mood,
                reason: .fewerThanTwoAnswers("iʿrāb needs the muḍāriʿ in more than one state")),
            RetiredRule(judgementCategory: .voice, reason: .fewerThanTwoAnswers("only one voice reachable")),
        ])
}

/// The same verbs asked as derived nouns, in one form only: which form is no
/// longer a question.
///
/// Used by: the tests below.
private func oneFormDerived() throws -> Relevance {
    .questionKinds(
        live: [try questionRule(.derivedPick), try questionRule(.derivedKind)],
        retired: [
            RetiredRule(judgementCategory: .derivedForm, reason: .fewerThanTwoAnswers("only one form selected")),
        ])
}

/// Compiles only for a Sendable type.
///
/// Used by: everyRuleValueCanBeHandedToAnotherThread.
private func requireSendable<Value: Sendable>(_: Value.Type) {}

@Suite("Relevance")
struct RelevanceTests {
    /// A parse session's ticks are its live rows, in card order.
    @Test func aParseCardTicksItsLiveRows() throws {
        #expect(try firstOpenParse().liveCategories == [.form, .tense, .doer])
    }

    /// Another session's ticks are its live kinds.
    @Test func otherSessionsTickTheirLiveKinds() throws {
        #expect(try oneFormDerived().liveCategories == [.derivedPick, .derivedKind])
    }

    /// Both read their retired lines the same way: a category and a reason.
    @Test func bothListWhatIsRetiredTheSameWay() throws {
        #expect(try firstOpenParse().retired.map(\.judgementCategory) == [.mood, .voice])
        #expect(try firstOpenParse().retired.last?.reason == .fewerThanTwoAnswers("only one voice reachable"))
        #expect(try oneFormDerived().retired == [
            RetiredRule(judgementCategory: .derivedForm, reason: .fewerThanTwoAnswers("only one form selected")),
        ])
    }

    /// A row the run dropped for the session is retired for its own reason, apart
    /// from the pool's.
    @Test func aRowDroppedForTheSessionSaysSo() throws {
        let dropped = Relevance.parseCard(
            live: [try axisRule(.form), try axisRule(.doer)],
            retired: [RetiredRule(judgementCategory: .voice, reason: .noWordFitsEveryRow)])
        #expect(dropped.liveCategories == [.form, .doer])
        #expect(dropped.retired.first?.reason == .noWordFitsEveryRow)
        #expect(RetirementReason.noWordFitsEveryRow != .fewerThanTwoAnswers("only one voice reachable"))
    }

    /// A count says what it counts: words for a parse session, questions otherwise.
    @Test func aCountCarriesItsUnit() {
        #expect(QuestionCount.words(1400) != QuestionCount.questions(1400))
        #expect(QuestionCount.questions(423) == .questions(141 * 3))
    }

    /// Relevance is decided off the main thread with the pool, so every part of
    /// its answer must be able to come back.
    @Test func everyRuleValueCanBeHandedToAnotherThread() {
        requireSendable(ParseAxisRule.self)
        requireSendable(QuestionRule.self)
        requireSendable(LiveRule.self)
        requireSendable(Relevance.self)
        requireSendable(RetiredRule.self)
        requireSendable(RetirementReason.self)
        requireSendable(QuestionCount.self)
    }
}
