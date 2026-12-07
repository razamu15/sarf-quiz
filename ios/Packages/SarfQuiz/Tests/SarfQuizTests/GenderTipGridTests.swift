// The Gender row's cell check: every word of the lexicon finds a written cell, and docs/tips/gender.md is current.

import SarfCore
import Testing
@testable import SarfQuiz

@Suite("Gender tip grids")
struct GenderTipGridTests {
    private let words: [ChartWord]

    init() throws {
        words = ChartWord.everyOne(in: try LexiconService.load(), using: try ConjugationService.load())
    }

    /// Every chart word reads a written cell: the both-were-right cell where its
    /// row marks both genders, and the it-was cell of its one gender otherwise.
    @Test func everyWordFindsAWrittenCell() {
        let readings = DoerReading.everyOne(of: words)
        #expect(!readings.isEmpty)
        let holes = readings.filter { reading in
            let right = Set(reading.rightSlots.flatMap { $0.gender.grammaticalGenders })
            if right.count > 1 { return GenderTips.bothWereRightCell(on: reading.word.wordSpec) == nil }
            return right.contains { GenderTips.itWasCell($0, on: reading.word.wordSpec) == nil }
        }
        #expect(holes.isEmpty, "no Gender cell for \(holes.prefix(5).map(\.name))")
    }

    /// Every tip the Gender table gives is one the report lists, and every tip it
    /// lists is given to some word.
    @Test func theReportListsExactlyTheTipsWordsGet() {
        let given = Set(GenderTipReport.landings(of: DoerReading.everyOne(of: words)).compactMap(\.tip))
        #expect(given == Set(GenderTipReport.tips))
    }

    /// Every example word of the Gender tips is a word the engine writes.
    @Test func everyExampleIsAnEngineWord() {
        #expect(TipExamples.notWritten(by: GenderTipReport.tips, in: words) == [])
    }

    /// docs/tips/gender.md is what the table and the engine give today.
    @Test func theReportIsCurrent() throws {
        try TipGridReport.check(GenderTipReport.text(of: words), against: "docs/tips/gender.md")
    }
}
