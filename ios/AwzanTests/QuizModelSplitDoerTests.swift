// The Quiz and Results models on a card that asks the doer's gender, person and number: its rows, its sheet, the Full table's outlined cells, and a miss.

import Foundation
import SarfCore
import Testing
@testable import Awzan
@testable import SarfQuiz

/// 09:30 UTC on 4 Nov 2026, when every answer here is given.
private let nineThirty = Date(timeIntervalSince1970: 1_793_784_600)

/// Practice's first-open verbs and charts: Form, Tense and the doer asked.
private let firstOpen = QuizPlan(quizType: .identify, tenses: [.madi, .mudari], voices: [.malum], moods: [.raf],
                                 forms: [.i, .ii, .x], verbTypes: [.salim], derivedNounTypes: Set(DerivedNounType.allCases), length: .fixed(10))

/// Every row live: both voices and two moods as well.
private let everyRow = QuizPlan(quizType: .identify, tenses: [.madi, .mudari], voices: [.malum, .majhul],
                                moods: [.raf, .nasb], forms: [.i, .ii], verbTypes: [.salim], derivedNounTypes: Set(DerivedNounType.allCases), length: .fixed(10))

/// A parse pool that asked something other than a parse card.
private struct NotAParseCard: Error {}

@MainActor
@Suite("The Quiz and Results models with the doer split")
struct QuizModelSplitDoerTests {
    private static let bundled = Result { (lexicon: try LexiconService.load(), conjugation: try ConjugationService.load()) }

    /// تَنْصُرُ's card from `plan`'s pool, its doer asked as `style` says, and the pool.
    private func taNsuru(_ style: DoerQuestionStyle, in plan: QuizPlan = firstOpen) throws
        -> (question: Question, pool: WordPool) {
        let (lexicon, conjugation) = try Self.bundled.get()
        let pool = WordPool(plan: plan, lexicon: lexicon, conjugation: conjugation)
        let root = try #require(lexicon.root(forKey: "نصر"))
        let spec = ConjugationSpec(root: root, form: .i, shape: .mudariMalumRaf)
        let drawn = DrawnWord(conjugationSpec: spec, slot: .p3fs, word: try #require(conjugation.conjugate(spec, slot: .p3fs)))
        guard case .parseCard(let live, _) = Relevance(of: pool, droppedForSession: [], doerQuestionStyle: style) else {
            Issue.record("a parse pool asks a parse card")
            throw NotAParseCard()
        }
        var random = SeededRandomSource(seed: 1)
        return (parseQuestion(asking: live, about: drawn, in: pool, using: &random), pool)
    }

    /// A model over a run asking only this card.
    private func model(asking card: (question: Question, pool: WordPool), _ style: DoerQuestionStyle) -> QuizModel {
        QuizModel(run: QuizRun.start(asking: [card.question], from: card.pool, doerQuestionStyle: style,
                                     recorder: NoHistoryRecorder(), now: { nineThirty }), doerRowName: .pronoun)
    }

    /// Taps every row's right chips but `wrongAxis`'s, where only `wrongPick` is tapped, then checks.
    private func answer(_ model: QuizModel, _ question: Question, wrongAxis: ParseAxis, wrongPick: OptionKey) throws {
        guard case .parse(let rows) = question.response else { Issue.record("not a parse card"); return }
        for row in rows where row.axis != wrongAxis {
            let picks = row.selectionRule == .one ? Array(row.correctKeys.prefix(1)) : row.correctKeys
            for key in picks { model.tapChip(key, in: row.axis) }
        }
        model.tapChip(wrongPick, in: wrongAxis)
        model.check()
    }

    /// The three rows stand where the doer row stood, each labelled, many-pick, its chips named in both languages.
    @Test func theCardShowsGenderPersonAndNumber() throws {
        let model = model(asking: try taNsuru(.genderPersonNumber), .genderPersonNumber)
        guard case .parse(let rows) = model.answerArea else { Issue.record("not a parse card"); return }
        #expect(rows.map(\.label) == ["Form", "Tense", "Gender", "Person", "Number"])
        #expect(rows.map(\.level) == [.top, .top, .top, .top, .top])
        #expect(rows.suffix(3).map(\.picking) == [.many, .many, .many])
        #expect(rows[2].chips.map(\.label) == [ChipLabel(english: "masculine", arabic: "مُذَكَّر"),
                                               ChipLabel(english: "feminine", arabic: "مُؤَنَّث")])
        #expect(rows[3].chips.map(\.label) == [ChipLabel(english: "1st", arabic: "مُتَكَلِّم"),
                                               ChipLabel(english: "2nd", arabic: "مُخَاطَب"),
                                               ChipLabel(english: "3rd", arabic: "غَائِب")])
        #expect(rows[4].chips.map(\.label) == [ChipLabel(english: "singular", arabic: "مُفْرَد"),
                                               ChipLabel(english: "dual", arabic: "مُثَنًّى"),
                                               ChipLabel(english: "plural", arabic: "جَمْع")])
    }

    /// She alone on Gender: the sheet names the Gender row as missed.
    @Test func theSheetNamesTheRowMissed() throws {
        let card = try taNsuru(.genderPersonNumber)
        let model = model(asking: card, .genderPersonNumber)
        try answer(model, card.question, wrongAxis: .gender, wrongPick: .grammaticalGender(.feminine))
        #expect(model.answerSheet?.verdictNote == "1 mistake")
        #expect(model.answerSheet?.incorrectRows == ["Gender"])
        #expect(model.firstMissedAxis == .gender)
        // Its Explain card opens the same table the sheet does, outlining the cells the word
        // met, since a gender names no one cell.
        let (lexicon, conjugation) = try Self.bundled.get()
        let gender = try #require(model.rowExplanations(lexicon: lexicon, conjugation: conjugation)[.gender]?.table)
        #expect(gender.chart == model.answerSheet?.fullTable)
        #expect(gender.marks == .cellsTheWordMet)
        #expect(gender.answerLine == "It is masculine or feminine. You picked feminine ✓.")
    }

    /// Seven rows, six right: one mistake, and the row is named.
    @Test func sixOfSevenRowsRight() throws {
        let card = try taNsuru(.genderPersonNumber, in: everyRow)
        let model = model(asking: card, .genderPersonNumber)
        try answer(model, card.question, wrongAxis: .number, wrongPick: .grammaticalNumber(.dual))
        #expect(model.answerSheet?.verdictNote == "1 mistake")
        #expect(model.answerSheet?.incorrectRows == ["Number"])
    }

    /// The Full table outlines the same cells as on the doer card: she and you (m).
    @Test func theFullTableOutlinesTheSameCells() throws {
        let (lexicon, conjugation) = try Self.bundled.get()
        let split = try #require(QuizModel.fullTableChart(of: try taNsuru(.genderPersonNumber).question))
        let pronoun = try #require(QuizModel.fullTableChart(of: try taNsuru(.pronoun).question))
        #expect(split.outlinedSlots == [.p3ms, .p3fs, .p2ms, .p2fs])
        #expect(pronoun.outlinedSlots == [.p3fs, .p2ms])
        let splitPeek = QuizPeekModel(chart: split, lexicon: lexicon, conjugation: conjugation)
        let pronounPeek = QuizPeekModel(chart: pronoun, lexicon: lexicon, conjugation: conjugation)
        #expect(splitPeek.cells.filter { $0.mark == .met }.map(\.pronoun) == ["هِيَ", "أَنْتَ"])
        #expect(splitPeek.cells == pronounPeek.cells)
    }

    /// Results says what was picked on Gender beside what was right, and counts the row under its own name.
    @Test func aResultsMissNamesTheGenderRow() throws {
        let card = try taNsuru(.genderPersonNumber)
        let quiz = model(asking: card, .genderPersonNumber)
        try answer(quiz, card.question, wrongAxis: .gender, wrongPick: .grammaticalGender(.feminine))
        let results = ResultsModel(finished: quiz.run, doerRowName: .pronoun, readDayStreak: { 0 })
        let miss = try #require(results.misses.first)
        #expect(miss.saidSentences == [[
            .plain("Gender — you said "), .term("feminine"), .plain("; it is "), .term("masculine"), .plain(" and "),
            .term("feminine"), .plain("."),
        ]])
        #expect(results.byQuestion.first?.judgementCategory == .gender)
        #expect(results.byQuestion.first?.accuracy == Accuracy(correct: 0, answered: 1))
    }
}
