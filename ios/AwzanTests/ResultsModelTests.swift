// The Results model over seeded runs played to the end: all right, all wrong, a parse session, a written one, an endless one and one with no answers.

import SarfCore
import SarfQuiz
import Testing
@testable import Awzan

@MainActor
@Suite("The Results model over finished runs")
struct ResultsModelTests {
    /// A Sound verbs drill of five parse cards, every one right: nothing to look
    /// at again, every row five of five, and the same two ways out.
    @Test func aRunAllRightHasNothingToLookAtAgain() throws {
        let run = try ResultsRuns.drawn(ResultsRuns.parsePlan(.fixed(5)), as: .preset(.salim), seed: 1)
        try ResultsRuns.play(run) { _ in true }
        let model = ResultsModel(finished: run, doerRowName: .pronoun, readDayStreak: { 0 })

        #expect(model.sessionKind == .preset(.salim))
        #expect(model.quizType == .identify)
        #expect(model.score.correct == 5)
        #expect(model.score.answered == 5)
        #expect(model.misses.isEmpty)
        #expect(model.exits == [.sameSetupAgain, .done])
        #expect(!model.byQuestion.isEmpty)
        for row in model.byQuestion {
            #expect(row.accuracy.correct == 5, "\(row.judgementCategory)")
            #expect(row.accuracy.answered == 5, "\(row.judgementCategory)")
        }
        #expect(model.scoreShare == 1)
        #expect(model.title == "Done")
    }

    /// Match the meaning, five questions, every one wrong: each is a miss, in the
    /// order asked, with the same two ways out.
    @Test func aRunAllWrongMissesEveryQuestionInTheOrderAsked() throws {
        let run = try ResultsRuns.drawn(ResultsRuns.meaningPlan(.fixed(5)), as: .custom, seed: 2)
        try ResultsRuns.play(run) { _ in false }
        let model = ResultsModel(finished: run, doerRowName: .pronoun, readDayStreak: { 0 })

        #expect(model.quizType == .fromMeaning)
        #expect(model.score.correct == 0)
        #expect(model.score.answered == 5)
        #expect(model.misses.map(\.wordSpec) == run.questions.map(\.wordSpec))
        #expect(model.exits == [.sameSetupAgain, .done])
        #expect(model.byQuestion.map(\.judgementCategory) == [.fromMeaning])
        #expect(model.byQuestion.first?.accuracy.correct == 0)
        #expect(model.byQuestion.first?.accuracy.answered == 5)

        for (miss, question) in zip(model.misses, run.questions) {
            guard case .choice(_, let options) = question.response else {
                Issue.record("a meaning question is answered by picking")
                continue
            }
            let right = try #require(options.first { $0.isCorrect })
            let firstWrong = try #require(options.first { !$0.isCorrect })
            #expect(miss.whatWasSaid == .choice(picked: [firstWrong], right: [right]))
            guard case .word(let rightWord) = right.key else {
                Issue.record("a meaning option is a word")
                continue
            }
            // The word is the right option, behind its particle when one governs it.
            #expect(miss.word == [right.governingParticle, rightWord].compactMap { $0 }.joined(separator: " "))
            // Beside it, the one reading the question asked, not every reading of the word.
            guard case .meaning(let reading) = question.prompt else {
                Issue.record("a meaning question prompts with a reading")
                continue
            }
            #expect(miss.readings == [reading])
        }
    }

    /// Six parse cards, the first, third and fifth wrong on their first row: three
    /// misses, each listing only that row; that row leads By question at three of
    /// six, and the rows' totals add up to the cards times their rows.
    @Test func aParseSessionListsOnlyTheRowsMissed() throws {
        let run = try ResultsRuns.drawn(ResultsRuns.parsePlan(.fixed(6)), as: .custom, seed: 3)
        try ResultsRuns.play(run) { !$0.isMultiple(of: 2) }
        let model = ResultsModel(finished: run, doerRowName: .pronoun, readDayStreak: { 0 })
        let missed = [run.questions[0], run.questions[2], run.questions[4]]

        #expect(model.score.correct == 3)
        #expect(model.score.answered == 6)
        #expect(model.misses.map(\.wordSpec) == missed.map(\.wordSpec))
        #expect(model.exits == [.sameSetupAgain, .done])

        for (miss, question) in zip(model.misses, missed) {
            guard case .parse(let rows) = question.response, let firstRow = rows.first else {
                Issue.record("a parse card has rows")
                continue
            }
            let firstWrong = try #require(firstRow.options.first { !$0.isCorrect })
            let expected = ResultsModel.MissedRow(axis: firstRow.axis, picked: [firstWrong],
                                                  right: firstRow.options.filter(\.isCorrect))
            #expect(miss.whatWasSaid == .parse(rowsMissed: [expected]))
            guard case .word(let text, _) = question.prompt else {
                Issue.record("a parse card shows its word")
                continue
            }
            #expect(miss.word == text)
        }

        let rowsPerCard = try run.questions.map { question -> [ParseAxis] in
            guard case .parse(let rows) = question.response else { throw ResultsRunsError.notAParseCard }
            return rows.map(\.axis)
        }
        let firstAxis = try #require(rowsPerCard.first?.first)
        try #require(rowsPerCard.allSatisfy { $0 == rowsPerCard[0] }, "every card of the session asks the same rows")
        #expect(model.byQuestion.first?.judgementCategory == JudgementCategory(firstAxis))
        #expect(model.byQuestion.first?.accuracy.correct == 3)
        for row in model.byQuestion.dropFirst() {
            #expect(row.accuracy.correct == 6, "\(row.judgementCategory)")
        }
        #expect(model.byQuestion.map(\.accuracy.answered) == Array(repeating: 6, count: rowsPerCard[0].count))
        #expect(model.byQuestion.map(\.accuracy.answered).reduce(0, +) == 6 * rowsPerCard[0].count)
    }

    /// Write the word, four questions, every one wrong: each miss is the accepted
    /// word, beside what was typed and where it first differs.
    @Test func aWrittenWordsMissKeepsWhatWasTyped() throws {
        let run = try ResultsRuns.drawn(ResultsRuns.writePlan(.fixed(4)), as: .custom, seed: 4)
        try ResultsRuns.play(run) { _ in false }
        let model = ResultsModel(finished: run, doerRowName: .pronoun, readDayStreak: { 0 })

        #expect(model.misses.count == 4)
        #expect(model.byQuestion.map(\.judgementCategory) == [.produce])
        for (miss, answer) in zip(model.misses, run.answers) {
            guard case .typed(let acceptedWord) = answer.question.response,
                  case .typed(let text, let divergeAt) = answer.given else {
                Issue.record("a write-the-word question is answered by typing")
                continue
            }
            #expect(miss.word == acceptedWord)
            // A letter short: only the letter where it stops is marked.
            #expect(miss.whatWasSaid == .typed(text: String(acceptedWord.dropLast()),
                                               differingClusters: [try #require(divergeAt)]))
            #expect(text == String(acceptedWord.dropLast()))
        }
    }

    /// Endless Break down the word, ended after three: wrong, right, wrong. The fourth
    /// card it drew was never answered, so only the three are counted, and the two
    /// missed are the misses.
    @Test func anEndlessRunCountsOnlyWhatWasAnswered() throws {
        let run = try ResultsRuns.drawn(ResultsRuns.parsePlan(.endless), as: .endless, seed: 5)
        try ResultsRuns.answer(run, right: false)
        run.advance()
        try ResultsRuns.answer(run, right: true)
        run.advance()
        try ResultsRuns.answer(run, right: false)
        run.end(.finished)
        try #require(run.questions.count == 4, "the third check drew a fourth card")
        let model = ResultsModel(finished: run, doerRowName: .pronoun, readDayStreak: { 0 })

        #expect(model.sessionKind == .endless)
        #expect(model.score.correct == 1)
        #expect(model.score.answered == 3)
        let missed = [run.answers[0].question, run.answers[2].question]
        #expect(model.misses.map(\.wordSpec) == missed.map(\.wordSpec))
        #expect(model.exits == [.sameSetupAgain, .done])
        #expect(model.stoppedEarlyLine == nil)
        #expect(model.title == "Done")
        let verdictCount = run.answers.map(\.verdicts.count).reduce(0, +)
        #expect(model.byQuestion.map(\.accuracy.answered).reduce(0, +) == verdictCount)
    }

    /// A quiz of three quit after the first: Results says how far it got. Endless
    /// quizzes and finished ones say nothing of the kind.
    @Test func aQuitRunSaysWhereItStopped() throws {
        let run = try ResultsRuns.drawn(ResultsRuns.parsePlan(.fixed(3)), as: .custom, seed: 7)
        try ResultsRuns.answer(run, right: true)
        run.end(.quit)
        let model = ResultsModel(finished: run, doerRowName: .pronoun, readDayStreak: { 0 })

        #expect(model.stoppedEarly == ResultsModel.StoppedEarly(answered: 1, length: 3))
        #expect(model.stoppedEarlyLine == "You stopped after 1 of 3.")
        #expect(model.title == "Stopped")
        #expect(model.score.answered == 1)
        #expect(model.scoreShare == 1)
    }

    /// A run quit before its first check: no score to speak of, nothing to fill the
    /// ring with, nothing missed, no rows, and the same two ways out.
    @Test func aRunWithNoAnswersHasNothingInIt() throws {
        let run = try ResultsRuns.drawn(ResultsRuns.parsePlan(.fixed(3)), as: .custom, seed: 6)
        run.end(.quit)
        let model = ResultsModel(finished: run, doerRowName: .pronoun, readDayStreak: { 0 })

        #expect(model.sessionKind == .custom)
        #expect(model.score.correct == 0)
        #expect(model.score.answered == 0)
        #expect(model.misses.isEmpty)
        #expect(model.scoreShare == nil)
        #expect(model.byQuestion.isEmpty)
        #expect(model.exits == [.sameSetupAgain, .done])
    }
}

/// A drawn Break down the word run that asked something else.
///
/// Used by: ResultsModelTests.aParseSessionListsOnlyTheRowsMissed.
private enum ResultsRunsError: Error {
    case notAParseCard
}
