// The Iʿrāb row's cell check: every word of the lexicon finds a written cell in each grid it can reach, and docs/tips/irab.md is current.

import SarfCore
import Testing
@testable import SarfQuiz

@Suite("Iʿrāb tip grids")
struct IrabTipGridTests {
    private let conjugation: ConjugationService
    private let words: [ChartWord]

    init() throws {
        conjugation = try ConjugationService.load()
        words = ChartWord.everyOne(in: try LexiconService.load(), using: conjugation)
    }

    /// Every mabnī word, each māḍī, amr and muḍāriʿ of nūn al-niswa, reads a written cell.
    @Test func everyMabniWordFindsAWrittenCell() {
        let mabni = words.filter(IrabTipReport.isMabni)
        #expect(!mabni.isEmpty)
        let holes = TipGridReport.holes(in: mabni, lookUp: IrabTips.mabniAnsweredAsAStateCell(on:))
        #expect(holes.isEmpty, "no Iʿrāb cell for \(holes.prefix(5).map { "\($0.root.key) \($0.form) \($0.spelling)" })")
    }

    /// Every muḍāriʿ that takes iʿrāb reads a written cell in each of its grids.
    @Test func everyMurabWordFindsAWrittenCellInEachGrid() {
        let murab = words.filter { !IrabTipReport.isMabni($0) }
        #expect(!murab.isEmpty)
        for (name, _, grid) in IrabTipReport.murabGrids {
            let holes = TipGridReport.holes(in: murab) { IrabTips.cell(in: grid, on: $0) }
            #expect(holes.isEmpty, "no \(name) cell for \(holes.prefix(5).map { "\($0.root.key) \($0.form) \($0.spelling)" })")
        }
    }

    /// The check catches a hole: a grid with no row for a pronoun leaves its words out.
    @Test func theHoleCheckFailsOnAGridWithAHole() {
        let murab = Array(words.filter { !IrabTipReport.isMabni($0) }.prefix(20))
        #expect(TipGridReport.holes(in: murab) { IrabTips.cell(in: [:], on: $0) }.count == murab.count)
        #expect(TipGridReport.holes(in: murab) { IrabTips.cell(in: IrabTips.mabniSaidForAState, on: $0) }.isEmpty)
    }

    /// The report lists every tip the grids give, and every tip it lists is given to some word.
    @Test func theIrabReportListsEveryTipItsWordsGet() {
        let given = Set(IrabTipReport.landings(of: words, using: conjugation).compactMap(\.tip))
        #expect(given == Set(IrabTipReport.tips))
    }

    /// docs/tips/irab.md is what the grids and the engine give today.
    @Test func theIrabReportIsCurrent() throws {
        try TipGridReport.check(IrabTipReport.text(of: words, using: conjugation), against: "docs/tips/irab.md")
    }
}
