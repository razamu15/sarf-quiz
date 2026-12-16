// The Full table peek's model: the verb's citation, the chart's label, and every cell of the chart in order, the right ones outlined or an Explain card's picks marked.

import SarfCore
import SarfQuiz
import Testing
@testable import Awzan

@Suite("The Full table peek's words") @MainActor
struct QuizPeekModelTests {
    /// The bundled lexicon and service, loaded once.
    private static let bundled = Result { (lexicon: try LexiconService.load(), conjugation: try ConjugationService.load()) }

    /// The peek for a word of نصر, Form I, in `shape`, with `outlined` drawn as met.
    private func peek(_ shape: ChartShape, at slot: PronounSlot, outlined: Set<PronounSlot>,
                      marks: QuizModel.FullTableMarks = .cellsTheWordMet) throws -> QuizPeekModel {
        let (lexicon, conjugation) = try Self.bundled.get()
        let chart = QuizModel.FullTableChart(
            wordSpec: try LexiconWordSpecs.wordSpec("نصر", .i, .chartCell(shape: shape, slot: slot)),
            shape: shape, outlinedSlots: outlined, otherMoods: [])
        return QuizPeekModel(chart: chart, marks: marks, lexicon: lexicon, conjugation: conjugation)
    }

    /// The marks of the cells that have one, by pronoun, in chart order.
    private func marked(_ peek: QuizPeekModel) -> [String: ParadigmGridCellMark] {
        Dictionary(uniqueKeysWithValues: peek.cells.filter { $0.mark != .plain }.map { ($0.pronoun, $0.mark) })
    }

    /// تَنْصُرُ from its Pronoun card, she and he picked: she filled, you (m) hatched as also
    /// right, he crossed, and nothing outlined in gold.
    @Test func aPronounCardsTableMarksEachPick() throws {
        let peek = try peek(.mudariMalumRaf, at: .p3fs, outlined: [.p3fs, .p2ms],
                            marks: .pronounPicks(right: [.p3fs], wrong: [.p3ms]))
        #expect(marked(peek) == [
            "هُوَ": .pickedWrong(caption: "you picked"),
            "هِيَ": .pickedRight(caption: "you picked"),
            "أَنْتَ": .missedRight(caption: "also right"),
        ])
    }

    /// With no right pick, the right answers are just right, not also right.
    @Test func withNoRightPickTheRightCellsAreJustRight() throws {
        let peek = try peek(.mudariMalumRaf, at: .p3fs, outlined: [.p3fs, .p2ms],
                            marks: .pronounPicks(right: [], wrong: [.p3ms]))
        #expect(marked(peek) == [
            "هُوَ": .pickedWrong(caption: "you picked"),
            "هِيَ": .missedRight(caption: "right"),
            "أَنْتَ": .missedRight(caption: "right"),
        ])
    }

    /// A right pick is marked only where the chart spells the word, as the outline is:
    /// نَصَرُوا's past has no أَنْتُمْ spelt so, though the doer row counts it right.
    @Test func aRightPickTheChartSpellsOtherwiseIsNotMarked() throws {
        let peek = try peek(.madiMalum, at: .p3mp, outlined: [.p3mp, .p2mp],
                            marks: .pronounPicks(right: [.p3mp, .p2mp], wrong: []))
        #expect(marked(peek) == ["هُمْ": .pickedRight(caption: "you picked")])
    }

    /// The marks of the cells that have one, by slot: هُمَا and أَنْتُمَا each name two cells.
    private func markedBySlot(_ peek: QuizPeekModel, _ tense: Tense) -> [PronounSlot: ParadigmGridCellMark] {
        Dictionary(uniqueKeysWithValues: zip(tense.slots, peek.cells).filter { $0.1.mark != .plain }.map { ($0.0, $0.1.mark) })
    }

    /// تَنْصُرَانِ from its Gender card, feminine picked against masculine or feminine: هُمَا (f)
    /// and أَنْتُمَا (f) filled, أَنْتُمَا (m) hatched as also right.
    @Test func aGenderCardsTableFillsThePickedGender() throws {
        let peek = try peek(.mudariMalumRaf, at: .p3fd, outlined: [.p3fd, .p2md, .p2fd],
                            marks: .genderPicks(right: [.feminine], wrong: []))
        #expect(markedBySlot(peek, .mudari) == [
            .p3fd: .pickedRight(caption: "you picked"),
            .p2md: .missedRight(caption: "also right"),
            .p2fd: .pickedRight(caption: "you picked"),
        ])
    }

    /// يَنْصُرُ from its Gender card, feminine picked: هُوَ just right, هِيَ crossed.
    @Test func aWrongGenderPickIsCrossedWhereItsWordIs() throws {
        let peek = try peek(.mudariMalumRaf, at: .p3ms, outlined: [.p3ms],
                            marks: .genderPicks(right: [], wrong: [.feminine]))
        #expect(markedBySlot(peek, .mudari) == [
            .p3ms: .missedRight(caption: "right"),
            .p3fs: .pickedWrong(caption: "you picked"),
        ])
    }

    /// تَنْصُرُ from its Number card, dual picked: she and you (m) right, their duals crossed.
    @Test func aNumberCardsTableCrossesEachDual() throws {
        let peek = try peek(.mudariMalumRaf, at: .p3fs, outlined: [.p3fs, .p2ms],
                            marks: .numberPicks(right: [], wrong: [.dual]))
        #expect(markedBySlot(peek, .mudari) == [
            .p3fs: .missedRight(caption: "right"), .p2ms: .missedRight(caption: "right"),
            .p3fd: .pickedWrong(caption: "you picked"), .p2md: .pickedWrong(caption: "you picked"),
        ])
    }

    /// اُنْصُرْ from its Person card, 3rd picked: the command has no third, so only أَنْتَ is marked.
    @Test func aCommandsPersonCardCrossesNothing() throws {
        let command = try #require(ChartShape(tense: .amr, voice: .malum, mood: nil))
        let peek = try peek(command, at: .p2ms, outlined: [.p2ms], marks: .personPicks(right: [], wrong: [.third]))
        #expect(markedBySlot(peek, .amr) == [.p2ms: .missedRight(caption: "right")])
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
        #expect(peek.cells.first == ParadigmGridCell(pronoun: "هُوَ", word: "يَنْصُرُ", mark: .plain))
        #expect(peek.cells.filter { $0.mark == .met }.map(\.pronoun) == ["هِيَ", "أَنْتَ"])
        #expect(peek.cells.filter { $0.mark == .met }.map(\.word) == ["تَنْصُرُ", "تَنْصُرُ"])
    }

    /// A doer row can grade right another tense's pronoun that spells the word: تَكَاتَبُوا
    /// is past هُمْ and command أَنْتُمْ. Handed such a slot, the peek outlines only the
    /// cells of its chart that spell the word met: نَصَرُوا's هُمْ, not أَنْتُمْ, which the
    /// past spells نَصَرْتُمْ.
    @Test func aRightDoerOfAnotherTenseIsNotOutlinedHere() throws {
        let peek = try peek(.madiMalum, at: .p3mp, outlined: [.p3mp, .p2mp])
        #expect(peek.cells.filter { $0.mark == .met }.map(\.pronoun) == ["هُمْ"])
        #expect(peek.cells.filter { $0.mark == .met }.map(\.word) == ["نَصَرُوا"])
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
        #expect(peek.cells.map { $0.mark == .met } == [true, false, false, false, false, false])
    }
}
