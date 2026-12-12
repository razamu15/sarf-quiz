// The cells of a verb's charts that spell one word, through a plain import, as the app would ask for them.

import SarfCore
import SarfQuiz   // not @testable: this file sees SarfQuiz as the app does
import Testing

@Suite("The cells that spell a word")
struct ConjugationServiceCellsSpellingTests {
    private let lexicon: LexiconService
    private let conjugation: ConjugationService

    init() throws {
        lexicon = try LexiconService.load()
        conjugation = try ConjugationService.load()
    }

    /// The present active chart in this mood. Used by: the tests below.
    private func present(_ mood: Mood) throws -> ChartShape {
        try #require(ChartShape(tense: .mudari, voice: .malum, mood: mood))
    }

    /// تَرْمِي is marfūʿ هِيَ and أَنْتَ, and manṣūb and majzūm أَنْتِ: chart by chart, each in pronoun order.
    @Test func everyCellInChartOrderThenPronounOrder() throws {
        let ramaya = try #require(lexicon.root(forKey: "رمي"))
        let (raf, nasb, jazm) = try (present(.raf), present(.nasb), present(.jazm))
        #expect(conjugation.cells(spelling: "تَرْمِي", of: ramaya, in: .i, charts: [raf, nasb, jazm]) == [
            ChartCell(shape: raf, slot: .p3fs), ChartCell(shape: raf, slot: .p2ms),
            ChartCell(shape: nasb, slot: .p2fs), ChartCell(shape: jazm, slot: .p2fs),
        ])
    }

    /// Only the charts asked for are looked in, and a word none of them spells has no cell.
    @Test func onlyTheChartsAskedForAreLookedIn() throws {
        let ramaya = try #require(lexicon.root(forKey: "رمي"))
        let nasb = try present(.nasb)
        #expect(conjugation.cells(spelling: "تَرْمِي", of: ramaya, in: .i, charts: [nasb])
            == [ChartCell(shape: nasb, slot: .p2fs)])
        #expect(conjugation.cells(spelling: "تَرْمِي", of: ramaya, in: .i, charts: [.madiMalum]).isEmpty)
        #expect(conjugation.cells(spelling: "تَرْمِي", of: ramaya, in: .i, charts: []).isEmpty)
    }

    /// Mabnī for a past, a command and nūn al-niswa; the chart's mood for any other present.
    @Test func aCellNamesItsIrab() throws {
        let command = try #require(ChartShape(tense: .amr, voice: .malum, mood: nil))
        #expect(ChartCell(shape: .madiMalum, slot: .p3ms).irabState == .mabni)
        #expect(ChartCell(shape: command, slot: .p2ms).irabState == .mabni)
        #expect(try ChartCell(shape: present(.jazm), slot: .p2fp).irabState == .mabni)
        #expect(try ChartCell(shape: present(.raf), slot: .p2fs).irabState == .raf)
        #expect(try ChartCell(shape: present(.nasb), slot: .p2fs).irabState == .nasb)
        #expect(try ChartCell(shape: present(.jazm), slot: .p2fs).irabState == .jazm)
    }
}
