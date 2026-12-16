// The full table an Explain card opens: the marks a Gender, Person or Number card sends, and the cells those marks fill, hatch and cross.

import SarfCore
import Testing
@testable import Awzan
@testable import SarfQuiz

@Suite("The full table from an Explain card") @MainActor
struct QuizModelWhyTableTests {
    /// The present's dual cells: هُمَا (f), أَنْتُمَا (m), أَنْتُمَا (f), as تُقْصَيَا and تَنْصُرَانِ fill them.
    private static let presentDual: Set<PronounSlot> = [.p3fd, .p2md, .p2fd]

    /// The cells a card's marks pick out in a chart of `tense`.
    private func cells(_ marks: QuizModel.FullTableMarks, hits: Set<PronounSlot>,
                       in tense: Tense = .mudari) throws -> QuizModel.FullTablePickedCells {
        try #require(marks.pickedCells(hitSlots: hits, in: tense))
    }

    // MARK: Which marks a card sends

    /// تَنْصُرَانِ on a card asked by gender, person and number, its one row `axis` with `options`.
    private func taNsurani(_ axis: ParseAxis, _ options: [AnswerOption]) throws -> (Question, AxisRow) {
        let row = AxisRow(axis: axis, selectionRule: .many, options: options)
        let question = Question(
            category: .parse, wordSpec: try QuizModelQuestions.nasara(.mudari, .malum, .raf, .p3fd),
            prompt: .word(text: "تَنْصُرَانِ", gloss: "to help"), response: .parse(rows: [row]),
            feedback: Feedback(readings: [], word: "تَنْصُرَانِ", citation: "نَصَرَ يَنْصُرُ", facts: [], notes: []))
        return (question, row)
    }

    /// Gender, feminine picked against masculine or feminine: the gender picks, and the line
    /// over the table as it was.
    @Test func aGenderCardSendsItsPicks() throws {
        let (question, row) = try taNsurani(.gender, [
            QuizModelQuestions.option(.grammaticalGender(.masculine), true),
            QuizModelQuestions.option(.grammaticalGender(.feminine), true),
        ])
        let table = try #require(QuizModel.whyCardTable(
            of: question, row: row,
            judgement: AxisJudgement(axis: .gender, picked: [.grammaticalGender(.feminine)], isCorrect: false)))
        #expect(table.marks == .genderPicks(right: [.feminine], wrong: []))
        #expect(table.answerLine == "It is masculine or feminine. You picked feminine ✓.")
    }

    /// Person, 2nd right and 1st wrong: each in its set.
    @Test func aPersonCardSplitsItsPicks() throws {
        let (question, row) = try taNsurani(.person, [
            QuizModelQuestions.option(.grammaticalPerson(.first), false),
            QuizModelQuestions.option(.grammaticalPerson(.second), true),
            QuizModelQuestions.option(.grammaticalPerson(.third), true),
        ])
        let table = try #require(QuizModel.whyCardTable(
            of: question, row: row,
            judgement: AxisJudgement(axis: .person, picked: [.grammaticalPerson(.first), .grammaticalPerson(.second)],
                                     isCorrect: false)))
        #expect(table.marks == .personPicks(right: [.second], wrong: [.first]))
    }

    /// Number, singular picked against dual: a wrong pick alone.
    @Test func aNumberCardSendsAWrongPick() throws {
        let (question, row) = try taNsurani(.number, [
            QuizModelQuestions.option(.grammaticalNumber(.singular), false),
            QuizModelQuestions.option(.grammaticalNumber(.dual), true),
        ])
        let table = try #require(QuizModel.whyCardTable(
            of: question, row: row,
            judgement: AxisJudgement(axis: .number, picked: [.grammaticalNumber(.singular)], isCorrect: false)))
        #expect(table.marks == .numberPicks(right: [], wrong: [.singular]))
    }

    // MARK: Which cells the marks pick out

    /// تُقْصَيَا, feminine picked against masculine or feminine: هُمَا (f) and أَنْتُمَا (f) filled,
    /// أَنْتُمَا (m) hatched as also right, nothing crossed.
    @Test func aRightGenderPickFillsItsCellsAndHatchesTheRest() throws {
        let cells = try cells(.genderPicks(right: [.feminine], wrong: []), hits: Self.presentDual)
        #expect(cells == QuizModel.FullTablePickedCells(pickedRight: [.p3fd, .p2fd], rightLeftOut: [.p2md],
                                                        pickedWrong: [], aRightChipWasPicked: true))
    }

    /// يَنْصُرُ, feminine picked against masculine: هُوَ is right, هِيَ is what the pick makes.
    @Test func aWrongGenderPickCrossesTheCellItMakes() throws {
        let cells = try cells(.genderPicks(right: [], wrong: [.feminine]), hits: [.p3ms])
        #expect(cells == QuizModel.FullTablePickedCells(pickedRight: [], rightLeftOut: [.p3ms],
                                                        pickedWrong: [.p3fs], aRightChipWasPicked: false))
    }

    /// تَنْصُرَانِ, 2nd picked against 2nd or 3rd: both أَنْتُمَا filled, هُمَا (f) also right.
    @Test func aPersonCardWithTwoRightAnswers() throws {
        let cells = try cells(.personPicks(right: [.second], wrong: []), hits: Self.presentDual)
        #expect(cells == QuizModel.FullTablePickedCells(pickedRight: [.p2md, .p2fd], rightLeftOut: [.p3fd],
                                                        pickedWrong: [], aRightChipWasPicked: true))
    }

    /// The same with 1st picked too: no first-person dual, so it crosses nothing.
    @Test func aPersonPickWithNoSuchCellCrossesNothing() throws {
        let cells = try cells(.personPicks(right: [.second], wrong: [.first]), hits: Self.presentDual)
        #expect(cells.pickedWrong.isEmpty)
    }

    /// يَنْصُرُ, 1st picked: أَنَا is said by a man too, so the pick makes أَنْصُرُ.
    @Test func aFirstPersonPickMakesTheCommonCell() throws {
        let cells = try cells(.personPicks(right: [], wrong: [.first]), hits: [.p3ms])
        #expect(cells.pickedWrong == [.p1s])
    }

    /// أَنْصُرُ, 3rd picked: أَنَا is either gender, so the pick makes يَنْصُرُ and تَنْصُرُ.
    @Test func aThirdPersonPickFromTheCommonCellMakesBothGenders() throws {
        let cells = try cells(.personPicks(right: [], wrong: [.third]), hits: [.p1s])
        #expect(cells.pickedWrong == [.p3ms, .p3fs])
    }

    /// تَنْصُرُ, dual picked against singular: she and you (m) just right, their duals crossed.
    @Test func aWrongNumberPickCrossesEachCellsDual() throws {
        let cells = try cells(.numberPicks(right: [], wrong: [.dual]), hits: [.p3fs, .p2ms])
        #expect(cells == QuizModel.FullTablePickedCells(pickedRight: [], rightLeftOut: [.p3fs, .p2ms],
                                                        pickedWrong: [.p3fd, .p2md], aRightChipWasPicked: false))
    }

    /// نَنْصُرُ, singular picked against plural: نَحْنُ's singular is أَنَا.
    @Test func aNumberPickOnTheFirstPersonStaysFirst() throws {
        let cells = try cells(.numberPicks(right: [], wrong: [.singular]), hits: [.p1p])
        #expect(cells.pickedWrong == [.p1s])
    }

    /// اُنْصُرْ, 3rd picked against 2nd: the command has only "you", so nothing is crossed.
    @Test func aCommandHasNoCellForAThirdPersonPick() throws {
        let cells = try cells(.personPicks(right: [], wrong: [.third]), hits: [.p2ms], in: .amr)
        #expect(cells == QuizModel.FullTablePickedCells(pickedRight: [], rightLeftOut: [.p2ms],
                                                        pickedWrong: [], aRightChipWasPicked: false))
    }

    /// أَكْتُبُ, masculine alone picked: أَنَا is said in both, so it stays hatched.
    @Test func aCommonCellNeedsBothGendersPicked() throws {
        let cells = try cells(.genderPicks(right: [.masculine], wrong: []), hits: [.p1s])
        #expect(cells.pickedRight.isEmpty)
        #expect(cells.rightLeftOut == [.p1s])
    }

    /// A Pronoun card's picks are their own cells, as before.
    @Test func aPronounCardsPicksAreTheirCells() throws {
        let cells = try cells(.pronounPicks(right: [.p3fd], wrong: [.p3ms]), hits: Self.presentDual)
        #expect(cells == QuizModel.FullTablePickedCells(pickedRight: [.p3fd], rightLeftOut: [.p2md, .p2fd],
                                                        pickedWrong: [.p3ms], aRightChipWasPicked: true))
    }

    /// The sheet's own Full table has no picks.
    @Test func theSheetsTableHasNoPicks() {
        #expect(QuizModel.FullTableMarks.cellsTheWordMet.pickedCells(hitSlots: [.p3ms], in: .mudari) == nil)
    }
}
