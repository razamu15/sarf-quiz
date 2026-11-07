// A live rule over a pool: always live, or live while its own fact takes two values; asked of the wrong pool, it stops.

import SarfCore
import Testing
@testable import SarfQuiz

/// Every chart-cell fact. Used by: the tests below.
private let chartCellFacts: [ChartCellFact] = [.forms, .tenses, .moods, .voices, .pronounSlots]
/// Every derived-noun fact. Used by: the tests below.
private let derivedNounFacts: [DerivedNounFact] = [.derivedNounTypes, .forms]

/// Chart cells where every fact takes one value, or two for `varying`.
///
/// Used by: the tests below.
private func cells(varying: ChartCellFact?) -> PoolContents {
    .chartCells(ChartCellSummary(
        count: 2,
        forms: varying == .forms ? [.i, .ii] : [.i],
        tenses: varying == .tenses ? [.madi, .mudari] : [.mudari],
        moods: varying == .moods ? [.raf, .nasb] : [.raf],
        voices: varying == .voices ? [.malum, .majhul] : [.malum],
        pronounSlots: varying == .pronounSlots ? [.p3ms, .p3fs] : [.p3ms]))
}

/// Derived nouns where every fact takes one value, or two for `varying`.
///
/// Used by: the tests below.
private func nouns(varying: DerivedNounFact?) -> PoolContents {
    .derivedNouns(DerivedNounSummary(
        count: 2,
        derivedNounTypes: varying == .derivedNounTypes ? [.ismFail, .masdar] : [.ismFail],
        forms: varying == .forms ? [.i, .ii] : [.i]))
}

@Suite("Live rules over a pool")
struct LiveRulePoolTests {
    /// Writing a word is never a free point, even in a pool with nothing in it.
    @Test func alwaysIsLiveInAnyPool() {
        let empty = ChartCellSummary(count: 0, forms: [], tenses: [], moods: [], voices: [], pronounSlots: [])
        #expect(LiveRule.always.isLive(in: .chartCells(empty)))
        let noNouns = DerivedNounSummary(count: 0, derivedNounTypes: [], forms: [])
        #expect(LiveRule.always.isLive(in: .derivedNouns(noNouns)))
        #expect(LiveRule.always.isLive(in: cells(varying: nil)))
    }

    /// Each chart-cell rule counts its own fact: in cells where only the voices
    /// vary, only the rule on voices is live.
    @Test(arguments: chartCellFacts)
    func aChartCellRuleCountsItsOwnFact(varying: ChartCellFact) {
        for fact in chartCellFacts {
            let rule = LiveRule.whileChartCellsVary(fact, reason: "only one reachable")
            #expect(rule.isLive(in: cells(varying: varying)) == (fact == varying),
                    "\(fact) in cells varying \(varying)")
        }
    }

    /// Each derived-noun rule counts its own fact.
    @Test(arguments: derivedNounFacts)
    func aDerivedNounRuleCountsItsOwnFact(varying: DerivedNounFact) {
        for fact in derivedNounFacts {
            let rule = LiveRule.whileDerivedNounsVary(fact, reason: "only one reachable")
            #expect(rule.isLive(in: nouns(varying: varying)) == (fact == varying),
                    "\(fact) in nouns varying \(varying)")
        }
    }

    /// One value is a free point, and no value is none at all: both retire.
    @Test func fewerThanTwoValuesRetire() {
        let empty = ChartCellSummary(count: 0, forms: [], tenses: [], moods: [], voices: [], pronounSlots: [])
        for fact in chartCellFacts {
            let rule = LiveRule.whileChartCellsVary(fact, reason: "only one reachable")
            #expect(!rule.isLive(in: cells(varying: nil)), "\(fact), one value")
            #expect(!rule.isLive(in: .chartCells(empty)), "\(fact), no value")
        }
        let noNouns = DerivedNounSummary(count: 0, derivedNounTypes: [], forms: [])
        for fact in derivedNounFacts {
            let rule = LiveRule.whileDerivedNounsVary(fact, reason: "only one reachable")
            #expect(!rule.isLive(in: nouns(varying: nil)), "\(fact), one value")
            #expect(!rule.isLive(in: .derivedNouns(noNouns)), "\(fact), no value")
        }
    }

    /// All three moods are three answers, not one too many: more than two is live.
    @Test func threeValuesAreLive() {
        let threeMoods = ChartCellSummary(count: 3, forms: [.i], tenses: [.mudari], moods: [.raf, .nasb, .jazm],
                                          voices: [.malum], pronounSlots: [.p3ms])
        #expect(LiveRule.whileChartCellsVary(.moods, reason: "").isLive(in: .chartCells(threeMoods)))
    }

    // The iOS simulator has no exit tests, so these run only under `swift test` on the Mac.
    #if os(macOS)
    /// A rule on chart cells asked of derived nouns is a mistake in a registry,
    /// so it stops instead of retiring the rule as a pool with nothing to ask.
    @Test func aChartCellRuleStopsInADerivedNounPool() async {
        let result = await #expect(processExitsWith: .failure, observing: [\.standardErrorContent]) {
            let nouns = DerivedNounSummary(count: 2, derivedNounTypes: [.ismFail, .masdar], forms: [.i, .ii])
            _ = LiveRule.whileChartCellsVary(.tenses, reason: "only one tense selected")
                .isLive(in: .derivedNouns(nouns))
        }
        let standardError = String(decoding: result?.standardErrorContent ?? [], as: UTF8.self)
        #expect(standardError.contains("a rule counting the chart cells' tenses was asked of a pool of derived nouns"))
    }

    /// The other way round: a rule on derived nouns asked of chart cells stops too.
    @Test func aDerivedNounRuleStopsInAChartCellPool() async {
        let result = await #expect(processExitsWith: .failure, observing: [\.standardErrorContent]) {
            let cells = ChartCellSummary(count: 2, forms: [.i, .ii], tenses: [.madi], moods: [], voices: [.malum],
                                         pronounSlots: [.p3ms])
            _ = LiveRule.whileDerivedNounsVary(.forms, reason: "only one form selected")
                .isLive(in: .chartCells(cells))
        }
        let standardError = String(decoding: result?.standardErrorContent ?? [], as: UTF8.self)
        #expect(standardError.contains("a rule counting the derived nouns' forms was asked of a pool of chart cells"))
    }
    #endif
}
