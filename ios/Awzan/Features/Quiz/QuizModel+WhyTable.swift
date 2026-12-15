// The full table an Explain card opens: the sheet's chart, the row's picks it marks, and the one line over it that says the answer.

import SarfCore
import SarfQuiz

extension QuizModel {
    /// The full table a missed row's Explain card opens: the answer sheet's chart, what
    /// its cells mark, and the line over it that says the answer.
    ///
    ///     تَصْخَبَانِ, هُمَا (f) and هُوَ picked on Pronoun
    ///         It is هُمَا (f) or أَنْتُمَا (m, f). You picked هُمَا (f) ✓ and هُوَ ✕.
    ///         هُمَا (f) filled, both أَنْتُمَا hatched, هُوَ crossed
    ///
    /// Used by: RowExplanation, for the card's See the full table; QuizWhySection, which
    /// opens it; QuizModelWhyTableTests.
    struct WhyCardTable: Equatable {
        let chart: FullTableChart
        let marks: FullTableMarks
        let answerLine: String
    }

    /// What the full table marks on its cells.
    ///
    ///     cellsTheWordMet       every cell the word could be, outlined in gold: the sheet's
    ///                           Full table, Results', History's, and a Gender, Person or
    ///                           Number card's, whose picks name no one cell
    ///     pronounPicks          a Pronoun card's: each right pick filled, each right answer
    ///                           left out hatched, each wrong pick crossed
    ///
    /// Used by: WhyCardTable; QuizPeekModel, which marks the cells by it.
    enum FullTableMarks: Hashable {
        case cellsTheWordMet
        /// The Pronoun row's picks, split by the grading's own right answers.
        case pronounPicks(right: Set<PronounSlot>, wrong: Set<PronounSlot>)
    }

    /// The table a missed row's card opens, or nil for a row the table doesn't answer. A
    /// pick is right when the row counts it among its right chips, as grade() does.
    ///
    ///     تَصْخَبَانِ, Pronoun, هُمَا (f) and هُوَ picked   pronounPicks(right: [3fd], wrong: [3ms])
    ///     تَنْصُرُ, Gender, masculine picked              cellsTheWordMet
    ///     يُكْتَبُ, Voice                                   nil
    ///
    /// Used by: rowExplanations(lexicon:conjugation:); QuizModelWhyTableTests.
    static func whyCardTable(of question: Question, row: AxisRow, judgement: AxisJudgement) -> WhyCardTable? {
        guard row.axis.asksAboutThePronoun, let chart = fullTableChart(of: question) else { return nil }
        let rightKeys = row.correctKeys
        let pickedRight = judgement.picked.filter { rightKeys.contains($0) }
        let pickedWrong = judgement.picked.filter { !rightKeys.contains($0) }
        let marks: FullTableMarks
        switch row.axis {
        case .doer:
            marks = .pronounPicks(right: Set(pickedRight.map(pronounSlot)), wrong: Set(pickedWrong.map(pronounSlot)))
        // A Gender, Person or Number pick is one fact of the pronoun, not a cell.
        case .gender, .person, .number:
            marks = .cellsTheWordMet
        case .form, .tense, .mood, .voice:
            preconditionFailure("the table answers only the rows about the pronoun, not \(row.axis)")
        }
        return WhyCardTable(chart: chart, marks: marks,
                            answerLine: QuizCopy.tableAnswerLine(right: rightKeys, pickedRight: pickedRight,
                                                                 pickedWrong: pickedWrong))
    }

    /// The pronoun a doer row's chip names.
    ///
    /// Used by: whyCardTable(of:row:judgement:).
    private static func pronounSlot(_ key: OptionKey) -> PronounSlot {
        guard case .pronounSlot(let slot) = key else { preconditionFailure("the doer row has a \(key) chip") }
        return slot
    }
}
