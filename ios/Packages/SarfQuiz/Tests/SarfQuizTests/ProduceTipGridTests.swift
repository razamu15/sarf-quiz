// The Write the word row's cell check: every chart word of the lexicon finds a written cell in each grid, and its report is current.

import SarfCore
import Testing
@testable import SarfQuiz

@Suite("ProduceTip grids")
struct ProduceTipGridTests {
    private let words: [ChartWord]

    init() throws {
        words = ChartWord.everyOne(in: try LexiconService.load(), using: try ConjugationService.load())
    }

    /// Every word reads a written ending cell.
    @Test func everyWordFindsAWrittenEndingCell() {
        #expect(!words.isEmpty)
        let holes = TipGridReport.holes(in: words, lookUp: ProduceTips.endingCell(on:))
        #expect(holes.isEmpty, "no ending cell for \(holes.prefix(5).map { "\($0.root.key) \($0.form) \($0.spelling)" })")
    }

    /// Every word reads a written vowel cell.
    @Test func everyWordFindsAWrittenVowelCell() {
        let holes = TipGridReport.holes(in: words, lookUp: ProduceTips.vowelsCell(on:))
        #expect(holes.isEmpty, "no vowel cell for \(holes.prefix(5).map { "\($0.root.key) \($0.form) \($0.spelling)" })")
    }

    /// Every word reads a written letters cell.
    @Test func everyWordFindsAWrittenLettersCell() {
        let holes = TipGridReport.holes(in: words, lookUp: { ProduceTips.lettersByForm[$0.form]?[$0.verbType] })
        #expect(holes.isEmpty, "no letters cell for \(holes.prefix(5).map { "\($0.root.key) \($0.form) \($0.spelling)" })")
    }

    /// Every tip the grids give is one the report lists.
    @Test func theReportListsEveryTipItsWordsGet() {
        let given = Set(ProduceTipReport.landings(of: words).compactMap(\.tip))
        #expect(given.isSubset(of: Set(ProduceTipReport.tips)))
    }

    /// docs/tips/produce.md is what the grids and the engine give today.
    @Test func theReportIsCurrent() throws {
        try TipGridReport.check(ProduceTipReport.text(of: words), against: "docs/tips/produce.md")
    }
}
