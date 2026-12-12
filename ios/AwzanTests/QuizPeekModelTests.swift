// The Full table peek's model: the verb's citation, the chart's label, and every cell of the chart in order, the right ones outlined.

import SarfCore
import SarfQuiz
import Testing
@testable import Awzan

@Suite("The Full table peek's words") @MainActor
struct QuizPeekModelTests {
    /// The bundled lexicon and service, loaded once.
    private static let bundled = Result { (lexicon: try LexiconService.load(), conjugation: try ConjugationService.load()) }

    /// The peek for a word of نصر, Form I, in `shape`, with `outlined` drawn as met.
    private func peek(_ shape: ChartShape, at slot: PronounSlot, outlined: Set<PronounSlot>) throws -> QuizPeekModel {
        let (lexicon, conjugation) = try Self.bundled.get()
        let chart = QuizModel.FullTableChart(
            wordSpec: try LexiconWordSpecs.wordSpec("نصر", .i, .chartCell(shape: shape, slot: slot)),
            shape: shape, outlinedSlots: outlined, otherMoods: [])
        return QuizPeekModel(chart: chart, lexicon: lexicon, conjugation: conjugation)
    }

    /// تَنْصُرُ on a parse card: the present's fourteen cells under the verb's name, she and you (m) both
    /// outlined, as the card grades both right.
    @Test func aPresentChartOutlinesEveryRightDoer() throws {
        let peek = try peek(.mudariMalumRaf, at: .p3fs, outlined: [.p3fs, .p2ms])
        #expect(peek.citation == "نَصَرَ يَنْصُرُ")
        #expect(peek.chartLabel == "Form I · muḍāriʿ · maʿrūf · marfūʿ")
        #expect(peek.layout == .fullChart)
        #expect(peek.note == nil)
        #expect(peek.cells.map(\.pronoun) == [
            "هُوَ", "هُمَا", "هُمْ", "هِيَ", "هُمَا", "هُنَّ",
            "أَنْتَ", "أَنْتُمَا", "أَنْتُمْ", "أَنْتِ", "أَنْتُمَا", "أَنْتُنَّ", "أَنَا", "نَحْنُ",
        ])
        #expect(peek.cells.first == ParadigmGridCell(pronoun: "هُوَ", word: "يَنْصُرُ", isHit: false))
        #expect(peek.cells.filter(\.isHit).map(\.pronoun) == ["هِيَ", "أَنْتَ"])
        #expect(peek.cells.filter(\.isHit).map(\.word) == ["تَنْصُرُ", "تَنْصُرُ"])
    }

    /// A doer row can grade right another tense's pronoun that spells the word: تَكَاتَبُوا
    /// is past هُمْ and command أَنْتُمْ. Handed such a slot, the peek outlines only the
    /// cells of its chart that spell the word met: نَصَرُوا's هُمْ, not أَنْتُمْ, which the
    /// past spells نَصَرْتُمْ.
    @Test func aRightDoerOfAnotherTenseIsNotOutlinedHere() throws {
        let peek = try peek(.madiMalum, at: .p3mp, outlined: [.p3mp, .p2mp])
        #expect(peek.cells.filter(\.isHit).map(\.pronoun) == ["هُمْ"])
        #expect(peek.cells.filter(\.isHit).map(\.word) == ["نَصَرُوا"])
    }

    /// Every word is the chart's own, slot by slot.
    @Test func eachCellIsTheChartsWord() throws {
        let (lexicon, conjugation) = try Self.bundled.get()
        let root = try #require(lexicon.root(forKey: "نصر"))
        let words = try #require(conjugation.fullTable(ConjugationSpec(root: root, form: .i, shape: .madiMalum)))
        let peek = try peek(.madiMalum, at: .p1s, outlined: [.p1s])
        #expect(peek.cells.map(\.word) == PronounSlot.allCases.map { words[$0] })
    }

    /// The command is "you" alone: six cells in the grid's two rows.
    @Test func aCommandChartHasItsSixCells() throws {
        let command = try #require(ChartShape(tense: .amr, voice: .malum, mood: nil))
        let peek = try peek(command, at: .p2ms, outlined: [.p2ms])
        #expect(peek.layout == .command)
        #expect(peek.cells.map(\.pronoun) == ["أَنْتَ", "أَنْتُمَا", "أَنْتُمْ", "أَنْتِ", "أَنْتُمَا", "أَنْتُنَّ"])
        #expect(peek.cells.map(\.isHit) == [true, false, false, false, false, false])
    }
}
