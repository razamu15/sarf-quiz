// The Form row's cell check: every word of the lexicon finds a written cell in its tense's grid, and docs/tips/form.md is current.

import SarfCore
import Testing
@testable import SarfQuiz

@Suite("Form tip grids")
struct FormTipGridTests {
    private let words: [ChartWord]

    init() throws {
        let conjugation = try ConjugationService.load()
        words = ChartWord.everyOne(in: try LexiconService.load(), using: conjugation)
    }

    /// Every chart word of the lexicon reads a written Form cell.
    @Test func everyWordFindsAWrittenFormCell() {
        #expect(!words.isEmpty)
        let holes = TipGridReport.holes(in: words, lookUp: FormTips.wrongFormCell(on:))
        #expect(holes.isEmpty, "no Form cell for \(holes.prefix(5).map { "\($0.root.key) \($0.form) \($0.spelling)" })")
    }

    /// The check catches a hole: a grid with no row for a form leaves its words out.
    @Test func theHoleCheckFailsOnAGridWithAHole() {
        let formII = Array(words.filter { $0.form == .ii && $0.shape.tense == .madi }.prefix(20))
        #expect(!formII.isEmpty)
        var grid = FormTips.wrongFormInMadi
        grid[.ii] = nil
        #expect(TipGridReport.holes(in: formII) { grid[$0.form]?[$0.verbType] }.count == formII.count)
    }

    /// The report lists every tip the grids give, and every tip it lists is given to some word.
    @Test func theFormReportListsEveryTipItsWordsGet() {
        let given = Set(FormTipReport.landings(of: words).compactMap(\.tip))
        #expect(given == Set(FormTipReport.tips))
    }

    /// docs/tips/form.md is what the grids and the engine give today.
    @Test func theFormReportIsCurrent() throws {
        try TipGridReport.check(FormTipReport.text(of: words), against: "docs/tips/form.md")
    }
}
