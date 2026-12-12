// The doer row's cell check: every word of the lexicon finds a written cell, and docs/tips/doer.md is current.

import SarfCore
import Testing
@testable import SarfQuiz

@Suite("Doer tip grids")
struct DoerTipGridTests {
    private let words: [ChartWord]

    init() throws {
        words = ChartWord.everyOne(in: try LexiconService.load(), using: try ConjugationService.load())
    }

    /// Every chart word reads a written cell of the it-was grid for its own pronoun.
    @Test func everyWordFindsAWrittenItWasCell() {
        #expect(!words.isEmpty)
        let holes = TipGridReport.holes(in: words) { spec in spec.slot.flatMap { DoerTips.itWasCell($0, on: spec) } }
        #expect(holes.isEmpty, "no doer cell for \(holes.prefix(5).map { "\($0.root.key) \($0.form) \($0.spelling)" })")
    }

    /// Every word one tense writes for several pronouns reads a written
    /// written-the-same cell for them. One another tense spells too gets the two-tense tip.
    @Test func everySharedSpellingFindsAWrittenTheSameCell() {
        let shared = DoerReading.everyOne(of: words).filter { $0.rightSlots.count > 1 && !$0.spelledInAnotherTense }
        #expect(!shared.isEmpty)
        let holes = shared.filter { DoerTips.writtenTheSameCell(for: Set($0.rightSlots), on: $0.word.wordSpec) == nil }
        #expect(holes.isEmpty, "no written-the-same cell for \(holes.prefix(5).map { "\($0.name) \($0.rightSlots)" })")
    }

    /// Every tip the doer tables give is one the report lists, and every tip it
    /// lists is given to some word.
    @Test func theReportListsExactlyTheTipsWordsGet() {
        let given = Set(DoerTipReport.landings(of: DoerReading.everyOne(of: words)).compactMap(\.tip))
        #expect(given == Set(DoerTipReport.tips))
    }

    /// Every example word of the doer tips is a word the engine writes.
    @Test func everyExampleIsAnEngineWord() {
        #expect(TipExamples.notWritten(by: DoerTipReport.tips, in: words) == [])
    }

    /// docs/tips/doer.md is what the tables and the engine give today.
    @Test func theReportIsCurrent() throws {
        try TipGridReport.check(DoerTipReport.text(of: words), against: "docs/tips/doer.md")
    }
}
