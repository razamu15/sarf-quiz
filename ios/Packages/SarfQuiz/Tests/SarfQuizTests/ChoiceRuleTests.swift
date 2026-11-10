// The four choice kinds' rules: one pick each, and how many wrong options, as the JS builders count them.

import SarfCore
import Testing
@testable import SarfQuiz

@Suite("Choice rules")
struct ChoiceRuleTests {
    /// A rule is made by its memberwise init and read field by field, so a
    /// renamed field stops these tests building.
    @Test func aRuleIsItsPickAndItsWrongOptionRange() {
        let rule = ChoiceRule(selectionRule: .one, wrongOptionRange: 2...3)
        #expect(rule.selectionRule == .one)
        #expect(rule.wrongOptionRange == 2...3)
        #expect(rule == .fromMeaning)
    }

    /// Every choice kind is answered by one tap.
    @Test func everyChoiceKindTakesOnePick() {
        #expect(ChoiceRule.derivedPick.selectionRule == .one)
        #expect(ChoiceRule.derivedKind.selectionRule == .one)
        #expect(ChoiceRule.derivedForm.selectionRule == .one)
        #expect(ChoiceRule.fromMeaning.selectionRule == .one)
    }

    /// Pick the derivative shows up to three wrong words and needs two
    /// (`derived.js:51–52`). Which derivative it is shows the noun types the
    /// noun isn't: the other two, or only the maṣdar for مُشْتَقّ, both participles
    /// (`derived.js`, derivativeKindQuestion).
    @Test func theDerivedKindsWrongOptionRanges() {
        #expect(ChoiceRule.derivedPick.wrongOptionRange == 2...3)
        #expect(ChoiceRule.derivedKind.wrongOptionRange == 1...2)
        #expect(ChoiceRule.derivedKind.wrongOptionRange.upperBound == DerivedNounType.allCases.count - 1)
    }

    /// Which form it is from shows up to three wrong forms and needs two
    /// (`derived.js:113–114`). The meaning question shows four options in all
    /// and needs two wrong ones (`from-meaning.js:42`, `:78`).
    @Test func theFormAndMeaningKindsWrongOptionRanges() {
        #expect(ChoiceRule.derivedForm.wrongOptionRange == 2...3)
        #expect(ChoiceRule.fromMeaning.wrongOptionRange == 2...3)
    }

    /// A rule can go wherever a builder runs, off the main thread included. This
    /// stops building if the type stops being Sendable.
    @Test func aRuleCanBeHandedToAnotherThread() {
        let rule: any Sendable = ChoiceRule.fromMeaning
        #expect(rule is ChoiceRule)
    }
}
