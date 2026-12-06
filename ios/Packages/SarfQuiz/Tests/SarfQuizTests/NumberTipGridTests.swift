// The Number row's cell check: every word of the lexicon finds a written cell, and docs/tips/number.md is current.

import SarfCore
import Testing
@testable import SarfQuiz

@Suite("Number tip grids")
struct NumberTipGridTests {
    private let words: [ChartWord]

    init() throws {
        words = ChartWord.everyOne(in: try LexiconService.load(), using: try ConjugationService.load())
    }

    /// Every chart word reads a written cell for each number its row marks right.
    @Test func everyWordFindsAWrittenCell() {
        let readings = DoerReading.everyOne(of: words)
        #expect(!readings.isEmpty)
        let holes = readings.filter { reading in
            Set(reading.rightSlots.flatMap { $0.number.grammaticalNumbers }).contains { NumberTips.itWasCell($0, on: reading.word.wordSpec) == nil }
        }
        #expect(holes.isEmpty, "no Number cell for \(holes.prefix(5).map(\.name))")
    }

    /// Every tip the Number table gives is one the report lists, and every tip it
    /// lists is given to some word.
    @Test func theReportListsExactlyTheTipsWordsGet() {
        let given = Set(NumberTipReport.landings(of: DoerReading.everyOne(of: words)).compactMap(\.tip))
        #expect(given == Set(NumberTipReport.tips))
    }

    /// Every example word of the Number tips is a word the engine writes.
    @Test func everyExampleIsAnEngineWord() {
        #expect(TipExamples.notWritten(by: NumberTipReport.tips, in: words) == [])
    }

    /// docs/tips/number.md is what the table and the engine give today.
    @Test func theReportIsCurrent() throws {
        try TipGridReport.check(NumberTipReport.text(of: words), against: "docs/tips/number.md")
    }
}
