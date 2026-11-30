// The five parse rows as rules, typed out: their order, how each is picked, when each is live, and what each needs of the draw.
//
// Expected values are from web-prototype/js/quiz/parse-axes.js.

import Testing
@testable import SarfQuiz

@Suite("Parse axis rules")
struct ParseAxisRuleTests {
    /// Top to bottom: Form, Tense, Iʿrāb, Voice, Doer.
    @Test func theFiveRowsInCardOrder() {
        #expect(ParseAxisRule.all.map(\.axis) == [.form, .tense, .mood, .voice, .doer])
        #expect(Set(ParseAxisRule.all.map(\.axis) + ParseAxisRule.allSplittingTheDoer.map(\.axis))
            == Set(ParseAxis.allCases))
    }

    /// Form and Tense take one chip; the three rows a spelling can collapse take many.
    @Test func eachRowsSelectionRule() {
        #expect(ParseAxisRule.all.map(\.selectionRule) == [.one, .one, .many, .many, .many])
    }

    /// Each row counts its own fact of the pool's cells, and its reason is printed
    /// word for word.
    @Test func eachRowIsLiveWhileItsOwnFactVaries() {
        #expect(ParseAxisRule.all.map(\.liveRule) == [
            .whileChartCellsVary(.forms, reason: "only one form selected"),
            .whileChartCellsVary(.tenses, reason: "only one tense selected"),
            .whileChartCellsVary(.moods, reason: "iʿrāb needs the muḍāriʿ in more than one state"),
            .whileChartCellsVary(.voices, reason: "only one voice reachable"),
            .whileChartCellsVary(.pronounSlots, reason: "only one pronoun reachable"),
        ])
    }

    /// Only Voice and the doer ask anything of the drawn word.
    @Test func eachRowsDrawRequirement() {
        #expect(ParseAxisRule.all.map(\.drawRequirement) == [
            nil, nil, nil, .oppositeVoiceExists, .anotherSlotIsSpeltDifferently,
        ])
    }

    /// A row's verdicts count under its axis's own id: the doer row's are "doer".
    @Test func aRowCountsAsItsAxis() {
        for rule in ParseAxisRule.all {
            #expect(rule.judgementCategory == JudgementCategory(rule.axis))
            #expect(rule.judgementCategory.rawValue == rule.axis.rawValue)
        }
    }
}
