// The four choice kinds' rules: one pick each, and how many wrong options, as the JS builders count them.

import SarfCore
import Testing
@testable import SarfQuiz

@Suite("Choice rules")
struct ChoiceRuleTests {
    /// A rule is made by its memberwise init and read field by field, so a
    /// renamed field stops these tests building.
    @Test func aRuleIsItsKindItsPickAndItsWrongOptionCount() {
        let rule = ChoiceRule(category: .fromMeaning, selectionRule: .one, wrongOptionCount: 2...3)
        #expect(rule.category == .fromMeaning)
        #expect(rule.selectionRule == .one)
        #expect(rule.wrongOptionCount == 2...3)
        #expect(rule == .fromMeaning)
    }

    /// Each named rule is its own kind's.
    @Test func eachRuleIsForItsOwnKind() {
        #expect(ChoiceRule.derivedPick.category == .derivedPick)
        #expect(ChoiceRule.derivedKind.category == .derivedKind)
        #expect(ChoiceRule.derivedForm.category == .derivedForm)
        #expect(ChoiceRule.fromMeaning.category == .fromMeaning)
    }

    /// Every choice kind is answered by one tap.
    @Test func everyChoiceKindTakesOnePick() {
        for rule in [ChoiceRule.derivedPick, .derivedKind, .derivedForm, .fromMeaning] {
            #expect(rule.selectionRule == .one, "\(rule.category)")
        }
    }

    /// Pick the derivative shows up to three wrong words and needs two
    /// (`derived.js:51–52`). Which derivative it is shows the other two noun
    /// types (`derived.js:82`).
    @Test func theDerivedKindsWrongOptionCounts() {
        #expect(ChoiceRule.derivedPick.wrongOptionCount == 2...3)
        #expect(ChoiceRule.derivedKind.wrongOptionCount == 2...2)
        #expect(ChoiceRule.derivedKind.wrongOptionCount.upperBound == DerivedNounType.allCases.count - 1)
    }

    /// Which form it is from shows up to three wrong forms and needs two
    /// (`derived.js:113–114`). The meaning question shows four options in all
    /// and needs two wrong ones (`from-meaning.js:42`, `:78`).
    @Test func theFormAndMeaningKindsWrongOptionCounts() {
        #expect(ChoiceRule.derivedForm.wrongOptionCount == 2...3)
        #expect(ChoiceRule.fromMeaning.wrongOptionCount == 2...3)
    }

    /// A rule can go wherever a builder runs, off the main thread included. This
    /// stops building if the type stops being Sendable.
    @Test func aRuleCanBeHandedToAnotherThread() {
        let rule: any Sendable = ChoiceRule.fromMeaning
        #expect(rule is ChoiceRule)
    }
}
