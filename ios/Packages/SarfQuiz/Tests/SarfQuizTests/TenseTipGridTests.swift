// The Tense row's cell check: every word of the lexicon finds a written cell in each grid its tense is in, and docs/tips/tense.md is current.

import SarfCore
import Testing
@testable import SarfQuiz

@Suite("Tense tip grids")
struct TenseTipGridTests {
    private let words: [ChartWord]

    init() throws {
        let conjugation = try ConjugationService.load()
        words = ChartWord.everyOne(in: try LexiconService.load(), using: conjugation)
    }

    /// Every chart word of the lexicon reads a written cell in each grid that
    /// pairs its tense with another.
    @Test func everyWordFindsAWrittenCellInEachGrid() {
        #expect(!words.isEmpty)
        for (tenses, name, grid) in TenseTipReport.grids {
            let reached = words.filter { tenses.contains($0.shape.tense) }
            #expect(!reached.isEmpty)
            let holes = TipGridReport.holes(in: reached) { grid[$0.form] }
            #expect(holes.isEmpty, "no \(name) cell for \(holes.prefix(5).map { "\($0.root.key) \($0.form) \($0.spelling)" })")
        }
    }

    /// The check catches a hole: a grid with no cell for a form leaves its words out.
    @Test func theHoleCheckFailsOnAGridWithAHole() {
        let formV = Array(words.filter { $0.form == .v }.prefix(20))
        #expect(!formV.isEmpty)
        var grid = TenseTips.madiAndMudariMixedUp
        grid[.v] = nil
        #expect(TipGridReport.holes(in: formV) { grid[$0.form] }.count == formV.count)
    }

    /// The report lists every tip the grids give, and every tip it lists is given to some word.
    @Test func theTenseReportListsEveryTipItsWordsGet() {
        let given = Set(TenseTipReport.landings(of: words).compactMap(\.tip))
        #expect(given == Set(TenseTipReport.tips))
    }

    /// docs/tips/tense.md is what the grids and the engine give today.
    @Test func theTenseReportIsCurrent() throws {
        try TipGridReport.check(TenseTipReport.text(of: words), against: "docs/tips/tense.md")
    }
}
