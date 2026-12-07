// The Person row's cell check: every word of the lexicon finds a written cell, and docs/tips/person.md is current.

import SarfCore
import Testing
@testable import SarfQuiz

@Suite("Person tip grids")
struct PersonTipGridTests {
    private let words: [ChartWord]

    init() throws {
        words = ChartWord.everyOne(in: try LexiconService.load(), using: try ConjugationService.load())
    }

    /// Every chart word reads a written cell for each person its row marks right.
    @Test func everyWordFindsAWrittenCell() {
        let readings = DoerReading.everyOne(of: words)
        #expect(!readings.isEmpty)
        let holes = readings.filter { reading in
            Set(reading.rightSlots.flatMap { [$0.person] }).contains { PersonTips.itWasCell($0, on: reading.word.wordSpec) == nil }
        }
        #expect(holes.isEmpty, "no Person cell for \(holes.prefix(5).map(\.name))")
    }

    /// Every tip the Person table gives is one the report lists, and every tip it
    /// lists is given to some word.
    @Test func theReportListsExactlyTheTipsWordsGet() {
        let given = Set(PersonTipReport.landings(of: DoerReading.everyOne(of: words)).compactMap(\.tip))
        #expect(given == Set(PersonTipReport.tips))
    }

    /// Every example word of the Person tips is a word the engine writes.
    @Test func everyExampleIsAnEngineWord() {
        #expect(TipExamples.notWritten(by: PersonTipReport.tips, in: words) == [])
    }

    /// docs/tips/person.md is what the table and the engine give today.
    @Test func theReportIsCurrent() throws {
        try TipGridReport.check(PersonTipReport.text(of: words), against: "docs/tips/person.md")
    }
}
