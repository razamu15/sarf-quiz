// The Which derivative it is row's cell check: every noun of the lexicon finds a written cell, and its report is current.

import SarfCore
import Testing
@testable import SarfQuiz

@Suite("DerivedKindTip grids")
struct DerivedKindTipGridTests {
    private let words: [DerivedNounWord]

    init() throws {
        words = DerivedNounWord.everyOne(in: try LexiconService.load(), using: try ConjugationService.load())
    }

    /// Both grids write a cell for every form and verb type.
    @Test func bothGridsWriteEveryCell() {
        for grid in [DerivedKindTips.participlesMixedUp, DerivedKindTips.masdarAndParticipleMixedUp] {
            for form in VerbForm.allCases {
                for verbType in VerbType.allCases {
                    #expect(grid[form]?[verbType] != nil, "no cell for \(form.name) \(verbType)")
                }
            }
        }
    }

    /// Every noun reads a written cell for every type it can be mistaken for.
    @Test func everyNounFindsAWrittenCell() {
        #expect(!words.isEmpty)
        let holes = DerivedKindTipReport.landings(of: words).filter { $0.cellName.hasPrefix("not written") }
        #expect(holes.isEmpty, "no cell for \(holes.prefix(5).map(\.word.shown))")
    }

    /// Every tip the grids give is one the report lists.
    @Test func theReportListsEveryTipItsNounsGet() {
        let given = Set(DerivedKindTipReport.landings(of: words).compactMap(\.tip))
        #expect(given.isSubset(of: Set(DerivedKindTipReport.tips)))
    }

    /// docs/tips/derived-kind.md is what the grids and the engine give today.
    @Test func theReportIsCurrent() throws {
        try TipGridReport.check(DerivedKindTipReport.text(of: words), against: "docs/tips/derived-kind.md")
    }
}
