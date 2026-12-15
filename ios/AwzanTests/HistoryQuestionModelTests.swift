// A saved question shown exactly as offered: every chip or option in its saved order, what was picked and what was right, the sheet's words, and the cells Full table outlines.

import Foundation
import SarfCore
@testable import SarfQuiz
import Testing
@testable import Awzan

@MainActor
@Suite("A History question")
struct HistoryQuestionModelTests {
    private let at = HistoryContainer.answeredAt

    private func model(of answer: Answer, doerRowName: DoerRowName = .pronoun) throws -> HistoryQuestionModel {
        HistoryQuestionModel(HistoryQuestion(position: 3, answer: answer), fullTables: try HistoryRig.fullTables(),
                             doerRowName: doerRowName)
    }

    /// A parse card's rows, as the quiz draws them once checked.
    private func parseRows(of model: HistoryQuestionModel) -> [QuizModel.ShownParseRow] {
        guard case .parse(let rows) = model.answerArea else {
            Issue.record("a parse card's answers are its rows")
            return []
        }
        return rows
    }

    /// تَنْصُرُ with the doer row missed: every row's chips in their saved order,
    /// each picked or not and right or not, and grade()'s verdict per row.
    @Test func aParseCardShowsEveryChipInItsSavedOrder() throws {
        let answer = try SampleAnswers.parseAnswer(wrong: [.doer], at: at)
        let model = try model(of: answer)
        let rows = parseRows(of: model)
        #expect(rows.map(\.label) == ["Form", "Tense", "Iʿrāb", "Voice", "Pronoun"])
        #expect(rows.map(\.isCorrect) == [true, true, true, true, false])
        #expect(rows.map(\.level) == [.top, .top, .under, .top, .top])
        #expect(rows.map { $0.chips.map(\.key) } == [
            [.form(.i), .form(.iii), .form(.viii)],
            [.tense(.madi), .tense(.mudari), .tense(.amr)],
            [.irabState(.raf), .irabState(.nasb), .irabState(.jazm), .irabState(.mabni)],
            [.voice(.malum), .voice(.majhul)],
            [.pronounSlot(.p3ms), .pronounSlot(.p3fs), .pronounSlot(.p2ms), .pronounSlot(.p2fs)],
        ])
        #expect(rows.map { $0.chips.map(\.state) } == [
            [.correct, .rest, .rest],
            [.rest, .correct, .rest],
            [.correct, .rest, .rest, .rest],
            [.correct, .rest],
            [.rest, .correct, .missed, .rest],
        ])
        #expect(model.verdict == .cross)
        #expect(model.verdictWord == QuizCopy.notQuite)
        #expect(model.verdictNote == "1 mistake")
        #expect(model.incorrectRows == ["Pronoun"])
        #expect(model.typedMiss == nil)
        #expect(model.ask == QuizModel.Ask(sentence: answer.question.ask, hint: answer.question.hint,
                                           hintExample: answer.question.hintExample))
        #expect(model.position == 3)
    }

    /// The tips are the ones the quiz's sheet showed for the same answer: one for each
    /// missed row, under the row's name, in card order.
    @Test func theTipsAreTheSheets() throws {
        let answer = try SampleAnswers.parseAnswer(wrong: [.tense, .doer], at: at)
        let model = try model(of: answer)
        #expect(model.tips == QuizModel.answerSheetTips(for: answer, doerRowName: .pronoun))
        #expect(model.tips.map(\.rowName) == ["Tense", "Pronoun"])
    }

    /// The word on the doer's row is the one the screen was opened with: the row, the verdict
    /// line and the tip all say Subject, and nothing of it is saved with the answer.
    @Test func theDoerRowTakesTheWordItWasOpenedWith() throws {
        let answer = try SampleAnswers.parseAnswer(wrong: [.tense, .doer], at: at)
        let model = try model(of: answer, doerRowName: .subject)
        #expect(parseRows(of: model).map(\.label) == ["Form", "Tense", "Iʿrāb", "Voice", "Subject"])
        #expect(model.incorrectRows == ["Tense", "Subject"])
        #expect(model.tips.map(\.rowName) == ["Tense", "Subject"])
    }

    /// The same card with its doer asked as Gender, Person and Number: each of the
    /// three rows with its chips in order, picked and right.
    @Test func aSplitDoerCardShowsItsGenderPersonAndNumberRows() throws {
        let model = try model(of: try SampleAnswers.splitDoerParseAnswer(wrong: [.gender, .person], at: at))
        let rows = parseRows(of: model)
        #expect(rows.map(\.label) == ["Form", "Tense", "Iʿrāb", "Voice", "Gender", "Person", "Number"])
        #expect(rows.map(\.isCorrect) == [true, true, true, true, false, false, true])
        let doerRows = Array(rows.suffix(3))
        #expect(doerRows.map { $0.chips.map(\.key) } == [
            [.grammaticalGender(.masculine), .grammaticalGender(.feminine)],
            [.grammaticalPerson(.first), .grammaticalPerson(.second), .grammaticalPerson(.third)],
            [.grammaticalNumber(.singular), .grammaticalNumber(.dual), .grammaticalNumber(.plural)],
        ])
        #expect(doerRows.map { $0.chips.map(\.state) } == [
            [.missed, .correct],
            [.rest, .missed, .correct],
            [.correct, .rest, .rest],
        ])
        #expect(model.verdictNote == "2 mistakes")
        #expect(model.incorrectRows == ["Gender", "Person"])
    }

    /// A choice miss: the options in order, the one picked wrong, the right one
    /// missed; a derived noun has no chart.
    @Test func aChoiceMissShowsItsOptionsInOrder() throws {
        let model = try model(of: try SampleAnswers.whichNounAnswer(isCorrect: false, at: at))
        guard case .choice(let picking, let options) = model.answerArea else {
            Issue.record("a choice question's answers are its options")
            return
        }
        #expect(picking == .one)
        #expect(options.map(\.key) == [.derivedNounType(.ismFail), .derivedNounType(.ismMaful), .derivedNounType(.masdar)])
        #expect(options.map(\.state) == [.wrong, .missed, .rest])
        #expect(options.map(\.english) == [DerivedNounType.ismFail.term.english, DerivedNounType.ismMaful.term.english,
                                           DerivedNounType.masdar.term.english])
        #expect(model.verdictNote == nil)
        #expect(model.incorrectRows == nil)
        #expect(model.fullTable == .noChart)
    }

    /// A typed miss: the word as typed in the checked field, and the diff against
    /// the accepted word at the letter grade() found.
    @Test func aTypedMissShowsTheDiff() throws {
        let model = try model(of: try SampleAnswers.produceAnswer(isCorrect: false, at: at))
        #expect(model.answerArea == .typed(text: "يَنْصُرُ", isCorrect: false))
        #expect(model.typedMiss == QuizModel.TypedMiss(typed: "يَنْصُرُ", expected: "يَنْصُرَ", differingClusters: [3],
                                                       note: QuizCopy.divergesAt(3)))
        #expect(model.verdict == .cross)
    }

    /// A saved miss stores only the first letter it diverged at, but also both words,
    /// so History marks and counts the letters as the quiz sheet did.
    @Test func aSavedTypedMissIsMarkedAndCountedAsTheQuizDid() throws {
        let saved = try SampleAnswers.produceAnswer(isCorrect: false, at: at)
        let threeOff = Answer(question: saved.question, given: .typed(text: "يُنْصِرُ", divergeAt: 0),
                              isCorrect: false, answeredAt: at)
        #expect(try model(of: threeOff).typedMiss == QuizModel.TypedMiss(
            typed: "يُنْصِرُ", expected: "يَنْصُرَ", differingClusters: [0, 2, 3], note: "3 letters differ."))
    }

    /// A typed answer that was right: no diff, and the field right.
    @Test func aRightTypedAnswerHasNoDiff() throws {
        let model = try model(of: try SampleAnswers.produceAnswer(isCorrect: true, at: at))
        #expect(model.answerArea == .typed(text: "يَنْصُرَ", isCorrect: true))
        #expect(model.typedMiss == nil)
        #expect(model.verdictWord == QuizCopy.correct)
        #expect(model.tips.isEmpty)
    }

    /// Full table outlines the cells Results' See the table would: on تَنْصُرُ's card,
    /// she and you (m).
    @Test func fullTableOutlinesTheCellsTheCardGradesRight() throws {
        let answer = try SampleAnswers.parseAnswer(wrong: [.doer], at: at)
        let model = try model(of: answer)
        guard case .drawable(let chart) = model.fullTable else {
            Issue.record("تَنْصُرُ sits in a chart this version draws")
            return
        }
        #expect(chart == ResultsModel.Miss(answer, doerRowName: .pronoun).chart)
        let peek = try HistoryRig.fullTables().peek(chart)
        #expect(peek.cells.filter { $0.mark == .met }.map(\.pronoun) == ["هِيَ", "أَنْتَ"])
    }

    /// Write يَنْصُرَ outlines its own cell alone.
    @Test func fullTableOfAWrittenWordOutlinesItsCell() throws {
        let model = try model(of: try SampleAnswers.produceAnswer(isCorrect: false, at: at))
        guard case .drawable(let chart) = model.fullTable else {
            Issue.record("يَنْصُرَ sits in a chart this version draws")
            return
        }
        let peek = try HistoryRig.fullTables().peek(chart)
        #expect(peek.cells.filter { $0.mark == .met }.map(\.pronoun) == ["هُوَ"])
    }

    /// A saved majzūm أَنْتُنَّ opens the marfūʿ chart with its note, as the quiz did.
    @Test func fullTableOfAMabniPresentIsMarfuWithItsNote() throws {
        let card = try FullTableCards.card("نصر", .i, .jazm, .p2fp, irab: [.mabni], doer: [.p2fp])
        let answer = ResultsAnswers.parse(card, wrong: [.doer])
        guard case .drawable(let chart) = try model(of: answer).fullTable else {
            Issue.record("تَنْصُرْنَ sits in a chart this version draws")
            return
        }
        let peek = try HistoryRig.fullTables().peek(chart)
        #expect(peek.chartLabel == "Form I · muḍāriʿ · maʿrūf · marfūʿ")
        #expect(peek.cells.filter { $0.mark == .met }.map(\.pronoun) == ["أَنْتُنَّ"])
        #expect(peek.note == .mabniPresent(slot: .p2fp, word: "تَنْصُرْنَ"))
    }
}
