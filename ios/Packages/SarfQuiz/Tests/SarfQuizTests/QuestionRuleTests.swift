// The kinds of question outside the parse card as rules, typed out: one per kind, and when each is live.
//
// Expected values are from web-prototype/js/quiz/relevance.js.

import Testing
@testable import SarfQuiz

@Suite("Question rules")
struct QuestionRuleTests {
    /// Every kind but the parse card has a rule, once, in the order sessions list them.
    @Test func oneRuleForEachKindButTheParseCard() {
        #expect(QuestionRule.all.map(\.category) == [.derivedPick, .derivedKind, .derivedForm, .produce, .fromMeaning])
        #expect(Set(QuestionRule.all.map(\.category)) == Set(QuestionCategory.allCases).subtracting([.parse]))
    }

    /// The three derived-noun kinds retire with the pool's nouns, each with its own
    /// reason word for word; writing and meaning never retire.
    @Test func eachKindIsLiveWhileItsFactVaries() {
        #expect(QuestionRule.all.map(\.liveRule) == [
            .whileDerivedNounsVary(.derivedNounTypes, reason: "nothing to choose between"),
            .whileDerivedNounsVary(.derivedNounTypes, reason: "only one kind of derivative in scope"),
            .whileDerivedNounsVary(.forms, reason: "only one form selected"),
            .always,
            .always,
        ])
    }

    /// A kind counts facts of the pool its quiz type makes: only a derived-noun
    /// kind counts nouns, and it never counts chart cells.
    @Test func eachKindCountsItsOwnPoolsFacts() {
        for rule in QuestionRule.all {
            switch rule.liveRule {
            case .always:                break
            case .whileDerivedNounsVary: #expect(rule.category.quizType == .derived, "\(rule.category)")
            case .whileChartCellsVary:   #expect(rule.category.quizType != .derived, "\(rule.category)")
            }
        }
    }

    /// Each quiz type but the parse one has at least one kind.
    @Test func everyOtherQuizTypeHasAKind() {
        #expect(Set(QuestionRule.all.map(\.category.quizType)) == [.produce, .derived, .fromMeaning])
    }

    /// A kind's verdicts count under its own id: "derivedForm" for derivedForm.
    @Test func aKindCountsAsItsCategory() {
        for rule in QuestionRule.all {
            #expect(rule.judgementCategory == JudgementCategory(rule.category))
            #expect(rule.judgementCategory.rawValue == rule.category.rawValue)
        }
    }

    // The iOS simulator has no exit tests, so this one runs only under `swift test` on the Mac.
    #if os(macOS)
    /// A rule for the parse card is a mistake in the table, so reading its
    /// category stops the process instead of guessing one.
    @Test func aParseRuleStopsWhenItsCategoryIsRead() async {
        await #expect(processExitsWith: .failure) {
            _ = QuestionRule(category: .parse, liveRule: .always).judgementCategory
        }
    }
    #endif
}
