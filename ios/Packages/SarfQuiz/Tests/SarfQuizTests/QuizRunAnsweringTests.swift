// Picking, typing, checking, going on and ending: each intent changes what it should, and history hears each answer at once.

import Foundation
import Testing
@testable import SarfQuiz

/// The meaning sample with its rule turned to many, so a tap toggles.
///
/// Used by: pickingManyToggles.
private func manyPickChoice() throws -> Question {
    let question = try QuestionSamples.fromMeaning()
    guard case .choice(_, let options) = question.response else { throw NotAChoice() }
    return Question(category: question.category, wordSpec: question.wordSpec, prompt: question.prompt,
                    response: .choice(selectionRule: .many, options: options), feedback: question.feedback)
}

/// A sample was not the choice question it should be. Used by: manyPickChoice.
private struct NotAChoice: Error {}

/// A run given these questions, with the clock stopped at nine thirty, telling `recorder`.
///
/// Used by: the tests below.
@MainActor
private func givenRun(_ questions: [Question], recorder: any SessionRecorder = NoHistoryRecorder()) throws -> QuizRun {
    QuizRun.start(asking: questions, from: try QuizRunSamples.pool(QuizRunSamples.firstOpenPlan), recorder: recorder,
                  now: { QuizRunSamples.nineThirty })
}

@Suite("Answering a run") @MainActor
struct QuizRunAnsweringTests {
    /// On a one-pick question, a tap replaces the pick.
    @Test func pickingOneReplaces() throws {
        let run = try givenRun([try QuestionSamples.fromMeaning()])
        run.pick(.word("تُنْصَرُ"))
        run.pick(.word("تُنْصَرَ"))
        #expect(run.submission == .choice(picked: [.word("تُنْصَرَ")]))
        run.pick(.word("تُنْصَرَ"))
        #expect(run.submission == .choice(picked: [.word("تُنْصَرَ")]))
    }

    /// On a many-pick question, a tap toggles.
    @Test func pickingManyToggles() throws {
        let run = try givenRun([try manyPickChoice()])
        run.pick(.word("تُنْصَرُ"))
        run.pick(.word("تُنْصَرَ"))
        #expect(run.submission == .choice(picked: [.word("تُنْصَرُ"), .word("تُنْصَرَ")]))
        run.pick(.word("تُنْصَرُ"))
        #expect(run.submission == .choice(picked: [.word("تُنْصَرَ")]))
    }

    /// Each parse row picks by its own rule: Form replaces, the doer toggles, and the other rows stay as they were.
    @Test func aParseRowPicksByItsOwnRule() throws {
        let run = try givenRun([try QuestionSamples.parseCard()])
        run.pick(.form(.i), in: .form)
        run.pick(.form(.iii), in: .form)
        run.pick(.pronounSlot(.p3fs), in: .doer)
        run.pick(.pronounSlot(.p2ms), in: .doer)
        #expect(run.submission == .parse(picked: [.form: [.form(.iii)], .doer: [.pronounSlot(.p3fs), .pronounSlot(.p2ms)]]))
        run.pick(.pronounSlot(.p3fs), in: .doer)
        #expect(run.submission == .parse(picked: [.form: [.form(.iii)], .doer: [.pronounSlot(.p2ms)]]))
    }

    /// A row whose last chip is unticked is blank again, written as no entry.
    @Test func aRowUntickedToNothingIsBlank() throws {
        let run = try givenRun([try QuestionSamples.parseCard()])
        run.pick(.voice(.malum), in: .voice)
        run.pick(.voice(.malum), in: .voice)
        #expect(run.submission == .parse(picked: [:]))
    }

    /// What is typed is kept as typed: grading, not the run, trims and normalises it.
    @Test func whatIsTypedIsKeptAsTyped() throws {
        let run = try givenRun([try QuestionSamples.produce()])
        run.enterText("يَنْصُرُ ")
        #expect(run.submission == .typed(text: "يَنْصُرُ "))
        run.enterText("")
        #expect(run.submission == .typed(text: ""))
    }

    /// Check grades the submission, dated by the run's clock, adds the answer, and tells the recorder at once.
    @Test func checkGradesAndRecordsAtOnce() throws {
        let card = try QuestionSamples.parseCard()
        let recorder = RecorderKeepingALog()
        let run = try givenRun([card, try QuestionSamples.produce()], recorder: recorder)
        for (axis, keys) in rightPicks(for: try #require(parseRows(of: card))) {
            for key in keys { run.pick(key, in: axis) }
        }
        let submitted = run.submission
        let answer = run.check()
        #expect(answer == grade(card, submitted, answeredAt: QuizRunSamples.nineThirty))
        #expect(answer.isCorrect)
        #expect(run.answers == [answer])
        #expect(run.currentAnswer == answer)
        #expect(run.submission == submitted)
        #expect(recorder.log == ["open drillTheMisses", "record parse"])
        #expect(recorder.answersRecorded == [answer])
    }

    /// Next goes to the following question, with nothing picked in its own mode.
    @Test func advanceGoesOnWithNothingPicked() throws {
        let typed = try QuestionSamples.produce()
        let run = try givenRun([try QuestionSamples.parseCard(), typed])
        QuizRunSamples.answerRight(run)
        run.check()
        run.advance()
        #expect(run.currentIndex == 1)
        #expect(run.currentQuestion == typed)
        #expect(run.currentAnswer == nil)
        #expect(run.submission == .typed(text: ""))
    }

    /// End dates the session by the run's clock and tells the recorder; with no answers it ends too.
    @Test func endClosesTheSession() throws {
        let recorder = RecorderKeepingALog()
        let run = try givenRun([try QuestionSamples.parseCard()], recorder: recorder)
        run.end(.finished)
        #expect(run.endedAt == QuizRunSamples.nineThirty)
        #expect(recorder.log == ["open drillTheMisses", "close"])
        #expect(recorder.datesTold == [QuizRunSamples.nineThirty, QuizRunSamples.nineThirty])
    }

    /// A whole session tells the recorder once at the start, once for each answer in order, and once at the end.
    @Test func everyAnswerIsRecordedOnceInOrder() throws {
        let recorder = RecorderKeepingALog()
        let run = try #require(QuizRun.start(
            drawingFrom: try RunPools.walked(RunPools.firstOpenPlan(.produce, length: .fixed(3))), as: .custom,
            recorder: recorder, random: SeededRandomSource(seed: 1), now: { QuizRunSamples.nineThirty }))
        for index in 0..<3 {
            run.enterText("خطأ")
            run.check()
            #expect(recorder.answersRecorded == run.answers, "after answer \(index + 1)")
            if run.hasNext { run.advance() }
        }
        run.end(.finished)
        #expect(recorder.log == ["open custom", "record produce", "record produce", "record produce", "close"])
        #expect(recorder.answersRecorded.map(\.question) == run.questions)
    }

    /// A run of a set length draws nothing when a question is checked.
    @Test func aSetLengthDrawsNothingOnCheck() throws {
        let run = try #require(QuizRun.start(
            drawingFrom: try RunPools.walked(QuizRunSamples.firstOpenPlan), as: .custom, recorder: NoHistoryRecorder(),
            random: SeededRandomSource(seed: 1), now: { QuizRunSamples.nineThirty }))
        let drawn = run.questions
        QuizRunSamples.answerRight(run)
        run.check()
        #expect(run.questions == drawn)
    }

    /// An endless run draws its next question when the one on screen is checked, and only then.
    @Test func anEndlessRunDrawsTheNextOnCheck() throws {
        let run = try #require(QuizRun.start(
            drawingFrom: try RunPools.walked(QuizRunSamples.endlessPlan), as: .endless, recorder: NoHistoryRecorder(),
            random: SeededRandomSource(seed: 1), now: { QuizRunSamples.nineThirty }))
        #expect(run.questions.count == 1)
        #expect(!run.hasNext)
        QuizRunSamples.answerRight(run)
        run.check()
        #expect(run.questions.count == 2)
        #expect(run.hasNext)
        run.advance()
        #expect(run.questions.count == 2)
        guard case .drawnOneAtATime(let stream) = run.source else {
            Issue.record("an endless run lost its stream")
            return
        }
        #expect(stream.recentQuestions == run.questions.map(RecentQuestion.init))
    }

    /// An endless run whose next is already drawn draws no other when the one on screen is checked.
    @Test func anEndlessRunDrawsOnlyPastTheLast() throws {
        let stream = QuestionStream(random: SeededRandomSource(seed: 1))
        let questions = [try QuestionSamples.parseCard(), try QuestionSamples.produce()]
        let run = try QuizRunSamples.handMadeRun(source: .drawnOneAtATime(stream), plan: QuizRunSamples.endlessPlan,
                                                 questions: questions)
        QuizRunSamples.answerRight(run)
        run.check()
        #expect(run.questions == questions)
    }

    /// An endless run whose pool runs dry has no next after its last word: See results, endless or not.
    @Test func anEndlessRunThatRunsDryHasNoNext() throws {
        let run = try #require(QuizRun.start(
            drawingFrom: try RunPools.nasaraInThePast(length: .endless), as: .endless, recorder: NoHistoryRecorder(),
            random: SeededRandomSource(seed: 1), now: { QuizRunSamples.nineThirty }))
        var checked = 0
        // Bounded, so a run that never runs dry fails here instead of hanging every test behind it.
        for _ in 0..<20 {
            QuizRunSamples.answerRight(run)
            run.check()
            checked += 1
            guard run.hasNext else { break }
            run.advance()
        }
        #expect(checked == 13)
        #expect(run.answers.count == 13)
    }

    /// An endless Write the word session goes on past the 14 slots of a chart.
    @Test func anEndlessWriteTheWordSessionGoesPastFourteen() throws {
        let run = try #require(QuizRun.start(
            drawingFrom: try RunPools.walked(RunPools.firstOpenPlan(.produce, length: .endless)), as: .endless,
            recorder: NoHistoryRecorder(), random: SeededRandomSource(seed: 3), now: { QuizRunSamples.nineThirty }))
        for _ in 0..<40 {
            run.enterText("خطأ")
            run.check()
            #expect(run.hasNext)
            run.advance()
        }
        #expect(run.currentIndex == 40)
    }
}
