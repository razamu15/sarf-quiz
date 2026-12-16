// What the Full table peek shows over the quiz: the verb's name, the chart in words, a note, and every cell of the chart, the ones met outlined or an Explain card's picks marked.

import SarfCore
import SarfQuiz

// CHOICE: a struct worked out once in its init. The screen makes one when Full
// table is tapped and drops it when the peek closes; nothing in it changes.
/// The whole chart a question's word sits in, as the Full table peek shows it:
/// the verb's citation, the chart's label, and one cell per pronoun in chart
/// order, every cell the question grades right outlined. Opened from a Pronoun, Gender,
/// Person or Number row's Explain card, the row's picks are marked in their place: the
/// right ones filled, the right answers left out hatched, the wrong ones crossed.
///
///     تَنْصُرُ on a parse card   نَصَرَ يَنْصُرُ · Form I · muḍāriʿ · maʿrūf · marfūʿ
///                               fourteen cells, she and you (m) outlined
///     the same, from the card, he picked     he ✕ you picked, she and you (m) ✓ right
///     the same, from Number, dual picked     they two (f) and you two (m) ✕ you picked,
///                                            she and you (m) ✓ right
///
/// Used by: the Quiz screen, which makes one when the table is opened and keeps
/// it in its QuizPopUp while the peek is open; QuizTablePeekSection, which draws it; the Results screen, the same from a miss's pop-up;
/// QuizPeekModelTests.
@MainActor
struct QuizPeekModel {
    /// The verb, past and present: `نَصَرَ يَنْصُرُ`.
    let citation: String
    /// The chart in words: `Form I · muḍāriʿ · maʿrūf · marfūʿ`.
    let chartLabel: String
    /// Five rows of three for the past and present; two for the command.
    let layout: ParadigmGridLayout
    /// What the chart leaves out about the word; nil when it leaves out nothing.
    let note: FullTableNote?
    /// One cell per pronoun of the chart's tense, in chart order: he, they two,
    /// they; she, …; I, we.
    let cells: [ParadigmGridCell]

    /// Used by: the Quiz screen's Full table and an Explain card's See the full table, the
    /// Results screen's miss pop-up, and QuizPeekModelTests.
    // CHOICE: the marks default to the cells the word met, what every table shows but the
    // one an Explain card opens, so Results' and History's calls stay as they are.
    init(chart: QuizModel.FullTableChart, marks: QuizModel.FullTableMarks = .cellsTheWordMet,
         lexicon: LexiconService, conjugation: ConjugationService) {
        // The question's word was drawn from this lexicon, so its root is there.
        guard let root = lexicon.root(forKey: chart.wordSpec.rootKey) else {
            preconditionFailure("the peek's root \(chart.wordSpec.rootKey) is in the lexicon its question came from")
        }
        let form = chart.wordSpec.form
        guard let words = conjugation.fullTable(ConjugationSpec(root: root, form: form, shape: chart.shape)) else {
            preconditionFailure("the chart a question's word came from has words: \(root.key) \(form) \(chart.shape)")
        }
        // FUTURE FIX, half a citation: a verb with a past and no present has no
        // citation, and the peek stops, as the write-the-word builder does. No root
        // has one today.
        guard let citation = conjugation.citation(root, form: form) else {
            preconditionFailure("the peek's verb \(root.key) \(form) has a past and a present to be named by")
        }
        guard let drawnSlot = chart.wordSpec.slot, let drawnWord = words[drawnSlot] else {
            preconditionFailure("the peek's word sits in a cell of its chart: \(root.key) \(form) \(chart.shape)")
        }
        self.citation = citation
        chartLabel = chart.label
        layout = Self.layout(of: chart.shape.tense)
        let hitSlots = Self.hitSlots(of: chart, words: words, drawnWord: drawnWord)
        note = Self.note(for: chart, root: root, word: drawnWord, hitSlots: hitSlots, conjugation: conjugation)
        let pickedCells = marks.pickedCells(hitSlots: Set(hitSlots), in: chart.shape.tense)
        cells = chart.shape.tense.slots.map { slot in
            // A slot the chart has no word for keeps nil, and the grid draws a dash.
            ParadigmGridCell(pronoun: slot.term.arabic, word: words[slot],
                             mark: Self.mark(of: slot, pickedCells: pickedCells, hitSlots: hitSlots))
        }
    }

    /// How one cell is marked: outlined where the word fills it, or, from a card, as its
    /// picks mark it. A wrong pick's cross wins over the rest.
    ///
    ///     تَصْخَبَانِ, هُمَا (f) and هُوَ picked   هُوَ ✕ you picked · هُمَا (f) ✓ you picked · أَنْتُمَا ✓ also right
    ///     the same, هُوَ alone picked           هُوَ ✕ you picked · هُمَا (f) and أَنْتُمَا ✓ right
    ///
    /// Used by: init.
    private static func mark(of slot: PronounSlot, pickedCells: QuizModel.FullTablePickedCells?,
                             hitSlots: [PronounSlot]) -> ParadigmGridCellMark {
        guard let pickedCells else { return hitSlots.contains(slot) ? .met : .plain }
        if pickedCells.pickedWrong.contains(slot) { return .pickedWrong(caption: QuizCopy.tableYouPicked) }
        if pickedCells.pickedRight.contains(slot) { return .pickedRight(caption: QuizCopy.tableYouPicked) }
        if pickedCells.rightLeftOut.contains(slot) {
            return .missedRight(caption: pickedCells.aRightChipWasPicked ? QuizCopy.tableAlsoRight : QuizCopy.tableRight)
        }
        return .plain
    }

    /// The slots whose cells are outlined, in chart order: the ones the question grades
    /// right whose cell spells the word met. A doer row also grades right another tense's
    /// pronoun, which this chart spells otherwise: تَكَاتَبُوا is the command's أَنْتُمْ too, and
    /// the past's أَنْتُمْ is تَكَاتَبْتُمْ.
    ///
    /// Used by: init.
    private static func hitSlots(of chart: QuizModel.FullTableChart, words: [PronounSlot: String],
                                 drawnWord: String) -> [PronounSlot] {
        chart.shape.tense.slots.filter { chart.outlinedSlots.contains($0) && words[$0] == drawnWord }
    }

    /// The grid's shape for a tense: the command has only "you".
    ///
    /// Used by: init.
    private static func layout(of tense: Tense) -> ParadigmGridLayout {
        switch tense {
        case .madi, .mudari: return .fullChart
        case .amr:           return .command
        }
    }
}
