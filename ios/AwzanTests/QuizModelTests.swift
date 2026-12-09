// The Quiz model over a seeded question of every kind: what it shows before Check, after a right answer and after a wrong one.

import Foundation
import SarfCore
import Synchronization
import Testing
@testable import Awzan
@testable import SarfQuiz

/// Every kind of question, so every prompt kind is driven: word (parse), spec
/// (produce), meaning (fromMeaning), derivedRequest (derivedPick) and derivedWord
/// (derivedKind, derivedForm).
private let everyCategory = QuestionCategory.allCases

/// A model over a run that asks one question of `category`, drawn by a seeded run
/// from Practice's first-open verbs.
///
/// Used by: the tests below.
@MainActor
private func modelAsking(_ category: QuestionCategory) throws -> QuizModel {
    QuizModel(run: try QuizModelRuns.asking([try QuizModelRuns.question(category)]), doerRowName: .pronoun)
}

/// Every option's or chip's state, in the order shown, with its key and whether it is right.
///
/// Used by: the tests below.
@MainActor
private func everyAnswer(_ model: QuizModel) -> [(key: OptionKey, isCorrect: Bool, state: AnswerState)] {
    switch (model.run.currentQuestion.response, model.answerArea) {
    case (.choice(_, let options), .choice(_, let shown)):
        return zip(options, shown).map { (key: $1.key, isCorrect: $0.isCorrect, state: $1.state) }
    case (.parse(let rows), .parse(let shownRows)):
        return zip(rows, shownRows).flatMap { row, shownRow in
            zip(row.options, shownRow.chips).map { (key: $1.key, isCorrect: $0.isCorrect, state: $1.state) }
        }
    case (.typed, .typed):
        return []
    default:
        Issue.record("the answer area is not in the question's mode: \(model.answerArea)")
        return []
    }
}

/// The keys a question offers, its options' or every row's chips', in the order it shows them. None for a typed one.
///
/// Used by: eachQuestionShowsItsOwnCard.
private func optionKeys(_ response: Response) -> [OptionKey] {
    switch response {
    case .choice(_, let options): return options.map(\.key)
    case .typed:                  return []
    case .parse(let rows):        return rows.flatMap { $0.options.map(\.key) }
    }
}

/// The keys the answer area shows, its options' or every row's chips', in order. None for the answer field.
///
/// Used by: eachQuestionShowsItsOwnCard.
private func shownKeys(_ answerArea: QuizModel.AnswerArea) -> [OptionKey] {
    switch answerArea {
    case .choice(_, let options): return options.map(\.key)
    case .typed:                  return []
    case .parse(let rows):        return rows.flatMap { $0.chips.map(\.key) }
    }
}

@Suite("The Quiz model, a question of each kind") @MainActor
struct QuizModelTests {
    // MARK: Before Check

    /// The card, full size, with its ask above it and hint under it; every answer untouched; no sheet.
    @Test(arguments: everyCategory)
    func beforeCheckTheCardIsFullAndNothingIsPicked(category: QuestionCategory) throws {
        let model = try modelAsking(category)
        let question = model.run.currentQuestion
        #expect(!model.isChecked)
        #expect(model.prompt == question.prompt)
        #expect(model.promptWordSpec == question.wordSpec)
        #expect(model.promptCardSize == .full)
        #expect(model.ask == QuizModel.Ask(sentence: question.ask, hint: question.hint,
                                           hintExample: question.hintExample))
        #expect(model.answerSheet == nil)
        #expect(model.firstMissedAxis == nil)
        #expect(model.barProgress == .fixedLength(now: 0, total: 1, count: "1 of 1"))
        #expect(everyAnswer(model).allSatisfy { $0.state == .untouched })
        // The answers are the question's own, in the order it shows them.
        switch (question.response, model.answerArea) {
        case (.choice(_, let options), .choice(let picking, let shown)):
            #expect(picking == .one)
            #expect(shown.map(\.key) == options.map(\.key))
            #expect(model.checkButton == .hidden)
        case (.typed, .typed(let text, let isCorrect)):
            #expect(text.isEmpty)
            #expect(isCorrect == nil)
            #expect(model.checkButton == .disabled)
        case (.parse(let rows), .parse(let shownRows)):
            #expect(shownRows.map(\.axis) == rows.map(\.axis))
            #expect(shownRows.allSatisfy { $0.isCorrect == nil && $0.verdict == nil })
            #expect(model.checkButton == .disabled)
        default:
            Issue.record("the answer area is not in the question's mode: \(model.answerArea)")
        }
    }

    /// A one-pick choice is answered by its tap, so its hint doesn't send the student to Check;
    /// a parse card, which needs Check, says so.
    @Test(arguments: everyCategory)
    func theHintMentionsCheckOnlyWhereATapDoesNotAnswer(category: QuestionCategory) throws {
        let model = try modelAsking(category)
        let ask = try #require(model.ask)
        let hint = ask.hint
        switch model.answerArea {
        case .choice(let picking, _):
            #expect(picking == .one)
            #expect(!hint.contains("Check"))
            #expect(ask.hintExample == nil)
        case .parse:
            #expect(hint.contains("Check"))
            #expect(ask.hintExample == nil)
        case .typed:
            // A typed word has no Check to mention; its hint shows a vowelled word instead.
            #expect(hint == "Put a ḥaraka on every letter:")
            #expect(ask.hintExample != nil)
        }
    }

    /// The first right option of a choice question, as the question holds it; nil for
    /// a typed question or a parse card, which scroll otherwise.
    private func firstRightOption(of response: Response) -> OptionKey? {
        guard case .choice(_, let options) = response else { return nil }
        return options.first(where: \.isCorrect)?.key
    }

    // MARK: A right answer

    /// Right: the card compacts and the ask goes; every right answer is correct and the rest at rest; the sheet
    /// says Correct, with no note, miss or tip, and See results on the last question.
    @Test(arguments: everyCategory)
    func aRightAnswer(category: QuestionCategory) throws {
        let model = try modelAsking(category)
        QuizModelAnswers.right(model)
        let question = model.run.currentQuestion
        #expect(model.isChecked)
        #expect(model.promptCardSize == .compact)
        #expect(model.ask == nil)
        #expect(model.checkButton == .hidden)
        #expect(model.firstMissedAxis == nil)
        #expect(model.firstRightOption == firstRightOption(of: question.response))
        for answer in everyAnswer(model) {
            #expect(answer.state == (answer.isCorrect ? .correct : .rest), "\(answer.key)")
        }
        if case .typed(_, let isCorrect) = model.answerArea { #expect(isCorrect == true) }
        if case .parse(let rows) = model.answerArea {
            #expect(rows.allSatisfy { $0.isCorrect == true && $0.verdict == .tick })
        }
        let sheet = try #require(model.answerSheet)
        #expect(sheet.isCorrect)
        #expect(sheet.verdict == .tick)
        #expect(sheet.verdictWord == "Correct")
        #expect(sheet.verdictNote == nil)
        #expect(sheet.typedMiss == nil)
        #expect(sheet.tips.isEmpty)
        #expect(sheet.facts == QuizModel.answerSheetFacts(of: question.feedback))
        #expect(sheet.readings == question.feedback.readings.map { "“\($0)”" })
        #expect(sheet.continueStep == .seeResults)
        #expect(sheet.continueLabel == "See results")
        // Only a word in a chart has a Full table.
        switch question.wordSpec.position {
        case .chartCell(let shape, _): #expect(sheet.fullTable?.shape == shape)
        case .derivedNoun:             #expect(sheet.fullTable == nil)
        }
    }

    // MARK: A wrong answer

    /// Wrong: the pick is wrong, the right answer it should have been is missed, the rest at rest; the sheet says
    /// Not quite, a parse card names its missed row, a typed word shows where it went wrong, and each missed row's
    /// tip is shown, under the row's name on a parse card and with no name on any other question.
    @Test(arguments: everyCategory)
    func aWrongAnswer(category: QuestionCategory) throws {
        let model = try modelAsking(category)
        try QuizModelAnswers.wrong(model)
        let answer = try #require(model.run.currentAnswer)
        let sheet = try #require(model.answerSheet)
        #expect(!sheet.isCorrect)
        #expect(sheet.verdict == .cross)
        #expect(sheet.verdictWord == "Not quite")
        let missedRowTips = Tip.forEachMissedRow(of: answer)
        #expect(sheet.tips.map(\.line) == missedRowTips.map { QuizCopy.tipLine($0.tip) })
        switch answer.question.response {
        case .parse:          #expect(sheet.tips.map(\.rowName) == missedRowTips.map { $0.category.label(doerRowName: .pronoun) })
        case .choice, .typed: #expect(sheet.tips.allSatisfy { $0.rowName == nil })
        }
        switch (answer.question.response, answer.given) {
        case (.choice, .choice(let picked)):
            for shown in everyAnswer(model) {
                let isPicked = picked.contains(shown.key)
                let expected: AnswerState = shown.isCorrect ? (isPicked ? .correct : .missed) : (isPicked ? .wrong : .rest)
                #expect(shown.state == expected, "\(shown.key)")
            }
            #expect(sheet.verdictNote == nil)
            #expect(sheet.typedMiss == nil)
            // The right answer is scrolled to, whichever was picked.
            #expect(model.firstRightOption == firstRightOption(of: answer.question.response))
            #expect(model.firstRightOption != nil)
        case (.typed(let acceptedWord), .typed(let text, let divergeAt)):
            guard case .typed(let typedSoFar) = model.run.submission else {
                Issue.record("not a typed submission")
                return
            }
            #expect(model.answerArea == .typed(text: typedSoFar, isCorrect: false))
            let divergeAt = try #require(divergeAt)
            let differing = try #require(SpellingDifference.between(text, acceptedWord)).clustersKnownToDiffer
            let note = differing.count == 1 ? "It diverges at letter \(divergeAt + 1)." : "\(differing.count) letters differ."
            #expect(sheet.typedMiss == QuizModel.TypedMiss(typed: text, expected: acceptedWord,
                                                           differingClusters: differing, note: note))
        case (.parse(let rows), .parse):
            guard case .parse(let shownRows) = model.answerArea else {
                Issue.record("not a parse card")
                return
            }
            let firstRow = try #require(rows.first)
            #expect(shownRows.map(\.isCorrect) == [false] + Array(repeating: true, count: rows.count - 1))
            #expect(shownRows.first?.verdict == .cross)
            #expect(model.firstMissedAxis == firstRow.axis)
            #expect(sheet.verdictNote == QuizCopy.rowsMissed(rightCount: rows.count - 1,
                                                              missedLabels: [firstRow.axis.label(doerRowName: .pronoun)]))
            // The first wrong chip was picked alone: it is wrong and the right one missed.
            let firstChips = try #require(shownRows.first?.chips)
            #expect(firstChips.filter { $0.state == .wrong }.count == 1)
            #expect(firstChips.filter { $0.state == .missed }.map(\.key) == firstRow.correctKeys)
            #expect(sheet.typedMiss == nil)
        default:
            Issue.record("the answer is not in its question's mode")
        }
    }

    // MARK: Going on

    /// Continue reads Continue while another question follows, and advancing puts it on screen blank and full size.
    @Test func continueGoesToTheNextQuestionBlank() throws {
        let model = QuizModel(run: try QuizModelRuns.drawn(.identify, length: .fixed(5)), doerRowName: .pronoun)
        QuizModelAnswers.right(model)
        let sheet = try #require(model.answerSheet)
        #expect(sheet.continueStep == .nextQuestion)
        #expect(sheet.continueLabel == "Continue")
        model.advance()
        #expect(!model.isChecked)
        #expect(model.answerSheet == nil)
        #expect(model.promptCardSize == .full)
        #expect(model.prompt == model.run.questions[1].prompt)
        #expect(model.promptWordSpec == model.run.questions[1].wordSpec)
        #expect(everyAnswer(model).allSatisfy { $0.state == .untouched })
        #expect(model.checkButton == .disabled)
    }

    /// Each question of a set length puts its own card on screen: its prompt, the word its root tiles and pills
    /// are read off, its ask, and its own options or chips, never the first question's. Before Check nothing on it
    /// is judged, and once checked its sheet is its own. The questions are answered wrong and right in turn, so a
    /// verdict, a missed row, a typed miss, a tip or a chart left over from the question before would show.
    @Test(arguments: QuizType.allCases)
    func eachQuestionShowsItsOwnCard(quizType: QuizType) throws {
        let model = QuizModel(run: try QuizModelRuns.drawn(quizType, length: .fixed(5)), doerRowName: .pronoun)
        let questions = model.run.questions
        // More than one word is asked, so a card stuck on one of them would show.
        #expect(Set(questions.map(\.wordSpec)).count > 1)
        for (index, question) in questions.enumerated() {
            let place: Comment = "question \(index + 1)"
            #expect(model.prompt == question.prompt, place)
            #expect(model.promptWordSpec == question.wordSpec, place)
            #expect(model.ask == QuizModel.Ask(sentence: question.ask, hint: question.hint,
                                               hintExample: question.hintExample), place)
            #expect(shownKeys(model.answerArea) == optionKeys(question.response), place)
            // Before Check: no verdict, no missed row, no sheet, every answer untouched.
            #expect(model.answerSheet == nil, place)
            #expect(model.firstMissedAxis == nil, place)
            #expect(model.firstRightOption == nil, place)
            #expect(everyAnswer(model).allSatisfy { $0.state == .untouched }, place)
            switch model.answerArea {
            case .choice:
                break
            case .typed(let text, let isCorrect):
                #expect(text.isEmpty, place)
                #expect(isCorrect == nil, place)
            case .parse(let rows):
                #expect(rows.allSatisfy { $0.isCorrect == nil && $0.verdict == nil }, place)
            }
            // The first, third and fifth answered wrong; the second and fourth right.
            let answersRight = !index.isMultiple(of: 2)
            if answersRight { QuizModelAnswers.right(model) } else { try QuizModelAnswers.wrong(model) }
            let sheet = try #require(model.answerSheet, place)
            #expect(sheet.isCorrect == answersRight, place)
            #expect(sheet.facts == QuizModel.answerSheetFacts(of: question.feedback), place)
            #expect(sheet.readings == question.feedback.readings.map(QuizCopy.quotedReading), place)
            if answersRight {
                #expect(sheet.verdictNote == nil, place)
                #expect(sheet.typedMiss == nil, place)
                #expect(sheet.tips.isEmpty, place)
            }
            switch question.wordSpec.position {
            case .chartCell:   #expect(sheet.fullTable?.wordSpec == question.wordSpec, place)
            case .derivedNoun: #expect(sheet.fullTable == nil, place)
            }
            if model.run.hasNext { model.advance() }
        }
    }

    /// The model reads the run each time: a view that read Check is told when a chip is tapped.
    @Test func aViewThatReadCheckIsToldWhenAChipIsTapped() throws {
        let model = QuizModel(run: try QuizModelRuns.drawn(.identify, length: .fixed(5)), doerRowName: .pronoun)
        guard case .parse(let rows) = model.run.currentQuestion.response, let row = rows.first,
              let key = row.correctKeys.first else {
            Issue.record("not a parse card")
            return
        }
        let changed = Mutex(false)
        withObservationTracking {
            _ = model.checkButton
        } onChange: {
            changed.withLock { $0 = true }
        }
        model.tapChip(key, in: row.axis)
        #expect(changed.withLock { $0 })
    }

    /// The model never ends the session: after See results, End quiz or Quit, ending it is the quiz cover's.
    @Test func theModelLeavesTheSessionOpen() throws {
        let model = try modelAsking(.parse)
        QuizModelAnswers.right(model)
        #expect(model.answerSheet?.continueStep == .seeResults)
        #expect(model.run.endedAt == nil)
    }
}
