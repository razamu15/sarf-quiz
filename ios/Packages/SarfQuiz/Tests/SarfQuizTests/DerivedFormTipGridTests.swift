// The Which form it is from row's cell check: every noun of the lexicon finds a written cell, and its report is current.

import SarfCore
import Testing
@testable import SarfQuiz

@Suite("DerivedFormTip grids")
struct DerivedFormTipGridTests {
    private let words: [DerivedNounWord]

    init() throws {
        words = DerivedNounWord.everyOne(in: try LexiconService.load(), using: try ConjugationService.load())
    }

    /// The three grids write a cell for every form and verb type.
    @Test func theGridsWriteEveryCell() {
        for grid in [DerivedFormTips.formOfIsmFail, DerivedFormTips.formOfIsmMaful, DerivedFormTips.formOfMasdar] {
            for form in VerbForm.allCases {
                for verbType in VerbType.allCases {
                    #expect(grid[form]?[verbType] != nil, "no cell for \(form.name) \(verbType)")
                }
            }
        }
    }

    /// Every noun reads a written cell.
    @Test func everyNounFindsAWrittenCell() {
        #expect(!words.isEmpty)
        let holes = words.filter { DerivedFormTips.cell(on: $0.wordSpec) == nil }
        #expect(holes.isEmpty, "no cell for \(holes.prefix(5).map(\.shown))")
    }

    /// Every tip the grids give is one the report lists.
    @Test func theReportListsEveryTipItsNounsGet() {
        let given = Set(DerivedFormTipReport.landings(of: words).compactMap(\.tip))
        #expect(given.isSubset(of: Set(DerivedFormTipReport.tips)))
    }

    /// docs/tips/derived-form.md is what the grids and the engine give today.
    @Test func theReportIsCurrent() throws {
        try TipGridReport.check(DerivedFormTipReport.text(of: words), against: "docs/tips/derived-form.md")
    }
}
