// The cell check: every word of the lexicon finds a written cell in each row's grids, and each row's report is current.
//
// A later row adds its grid here: one test that its lookup leaves no hole, and
// one that checks its report under docs/tips/.

import SarfCore
import Testing
@testable import SarfQuiz

@Suite("Tip grids")
struct TipGridTests {
    private let conjugation: ConjugationService
    private let words: [ChartWord]

    init() throws {
        conjugation = try ConjugationService.load()
        words = ChartWord.everyOne(in: try LexiconService.load(), using: conjugation)
    }

    /// Every chart word of the lexicon reads a written Voice cell.
    @Test func everyWordFindsAWrittenVoiceCell() {
        #expect(!words.isEmpty)
        let holes = TipGridReport.holes(in: words, lookUp: VoiceTips.mixedUpCell(on:))
        #expect(holes.isEmpty, "no Voice cell for \(holes.prefix(5).map { "\($0.root.key) \($0.form) \($0.spelling)" })")
    }

    /// The check catches a hole: a lookup that writes nothing leaves every word out.
    @Test func theHoleCheckFailsOnALookupWithAHole() {
        let sample = Array(words.prefix(20))
        #expect(TipGridReport.holes(in: sample, lookUp: { _ in nil }).count == sample.count)
        #expect(TipGridReport.holes(in: sample, lookUp: { _ in .noTip }).isEmpty)
    }

    /// No two tips share an id, across every row's report and the four tips of Pick the verb from its meaning.
    @Test func noTwoTipsShareAnId() {
        let listed: [[Tip]] = [
            VoiceTipReport.tips, FormTipReport.tips, TenseTipReport.tips, IrabTipReport.tips, DoerTipReport.tips,
            GenderTipReport.tips, PersonTipReport.tips, NumberTipReport.tips, DerivedKindTipReport.tips,
            DerivedFormTipReport.tips, ProduceTipReport.tips,
            [.fromMeaningWillNotIsLan, .fromMeaningDidNotIsLam, .fromMeaningPastOrPresent, .fromMeaningCommandIsAmr],
        ]
        // A tip two rows share is one tip: doerTwoTenses is listed by Doer, Gender and Person.
        let tips = Set(listed.flatMap { $0 })
        let shared = Dictionary(grouping: tips, by: \.id).filter { $0.value.count > 1 }.keys.sorted()
        #expect(shared.isEmpty, "more than one tip has the id \(shared)")
    }

    /// Every tip the Voice grids give is one the report lists.
    @Test func theVoiceReportListsEveryTipItsWordsGet() {
        let given = Set(VoiceTipReport.landings(of: words, using: conjugation).compactMap(\.tip))
        #expect(given.isSubset(of: Set(VoiceTipReport.tips)))
    }

    /// docs/tips/voice.md is what the grids and the engine give today.
    @Test func theVoiceReportIsCurrent() throws {
        try TipGridReport.check(VoiceTipReport.text(of: words, using: conjugation), against: "docs/tips/voice.md")
    }
}
