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
    ///     تُقْصَيَا, feminine picked on Gender
    ///         It is masculine or feminine. You picked feminine ✓.
    ///         هُمَا (f) and أَنْتُمَا (f) filled, أَنْتُمَا (m) hatched
    ///
    /// Used by: RowExplanation, for the card's See the full table; QuizWhySection, which
    /// opens it; QuizModelWhyTableTests.
    struct WhyCardTable: Equatable {
        let chart: FullTableChart
        let marks: FullTableMarks
        let answerLine: String
    }

    /// The table a missed row's card opens, or nil for a row the table doesn't answer. A
    /// pick is right when the row counts it among its right chips, as grade() does.
    ///
    ///     تَصْخَبَانِ, Pronoun, هُمَا (f) and هُوَ picked   pronounPicks(right: [3fd], wrong: [3ms])
    ///     تُقْصَيَا, Gender, feminine picked               genderPicks(right: [feminine], wrong: [])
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
        case .gender:
            marks = .genderPicks(right: Set(pickedRight.map(gender)), wrong: Set(pickedWrong.map(gender)))
        case .person:
            marks = .personPicks(right: Set(pickedRight.map(person)), wrong: Set(pickedWrong.map(person)))
        case .number:
            marks = .numberPicks(right: Set(pickedRight.map(number)), wrong: Set(pickedWrong.map(number)))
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

    /// The gender a Gender row's chip names.
    ///
    /// Used by: whyCardTable(of:row:judgement:).
    private static func gender(_ key: OptionKey) -> GrammaticalGender {
        guard case .grammaticalGender(let gender) = key else { preconditionFailure("the gender row has a \(key) chip") }
        return gender
    }

    /// The person a Person row's chip names.
    ///
    /// Used by: whyCardTable(of:row:judgement:).
    private static func person(_ key: OptionKey) -> GrammaticalPerson {
        guard case .grammaticalPerson(let person) = key else { preconditionFailure("the person row has a \(key) chip") }
        return person
    }

    /// The number a Number row's chip names.
    ///
    /// Used by: whyCardTable(of:row:judgement:).
    private static func number(_ key: OptionKey) -> GrammaticalNumber {
        guard case .grammaticalNumber(let number) = key else { preconditionFailure("the number row has a \(key) chip") }
        return number
    }
}
