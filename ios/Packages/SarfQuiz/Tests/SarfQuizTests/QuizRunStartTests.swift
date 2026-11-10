// The two starts: a set length drawn at once, endless one at a time, given questions as they were, and the session opened.

import Foundation
import Testing
@testable import SarfQuiz

/// A run drawn from `pool` with a seeded source and the samples' stopped clock.
///
/// Used by: the tests below.
@MainActor
private func drawnRun(from pool: WordPool, as sessionKind: SessionKind, seed: UInt64 = 1,
                      recorder: any SessionRecorder = NoHistoryRecorder()) -> QuizRun? {
    QuizRun.start(drawingFrom: pool, as: sessionKind, recorder: recorder, random: SeededRandomSource(seed: seed),
                  now: { QuizRunSamples.nineThirty })
}

/// Whether a parse card has a Voice row.
///
/// Used by: aRowDroppedPartWayIsAskedOnNoCard.
private func asksVoice(_ question: Question) -> Bool {
    guard case .parse(let rows) = question.response else { return false }
    return rows.contains { $0.axis == .voice }
}

@Suite("Starting a run") @MainActor
struct QuizRunStartTests {
    /// Practice for ten draws all ten at the start, puts the first on screen with nothing picked, and has
    /// dropped nothing.
    @Test func aSetLengthIsDrawnAtTheStart() throws {
        let pool = try RunPools.walked(QuizRunSamples.firstOpenPlan)
        let run = try #require(drawnRun(from: pool, as: .custom))
        #expect(run.sessionKind == .custom)
        #expect(run.plan == QuizRunSamples.firstOpenPlan)
        #expect(run.questions.count == 10)
        #expect(run.total == 10)
        #expect(!run.isEndless)
        #expect(run.currentIndex == 0)
        #expect(run.submission == .parse(picked: [:]))
        #expect(run.answers.isEmpty)
        #expect(run.endedAt == nil)
        guard case .drawnAtStart(let dropped) = run.source else {
            Issue.record("a set length was not drawn at the start")
            return
        }
        #expect(dropped.isEmpty)
    }

    /// A set length asks as many as the pool gives, when that is fewer than the plan asks.
    @Test func aSetLengthHasAsManyAsThePoolGives() throws {
        let run = try #require(drawnRun(from: try RunPools.nasaraInThePast(length: .fixed(20)), as: .custom))
        #expect(run.questions.count == 13)
        #expect(run.total == 13)
    }

    /// An endless run draws one question now and keeps the stream for the rest.
    @Test func anEndlessRunDrawsOneAtTheStart() throws {
        let run = try #require(drawnRun(from: try RunPools.walked(QuizRunSamples.endlessPlan), as: .endless))
        #expect(run.questions.count == 1)
        #expect(run.isEndless)
        #expect(run.total == nil)
        guard case .drawnOneAtATime(let stream) = run.source else {
            Issue.record("an endless run was not drawn one at a time")
            return
        }
        #expect(stream.recentQuestions == run.questions.map(RecentQuestion.init))
    }

    /// Same setup again takes either length, as the run before it had.
    @Test func aReplayTakesEitherLength() throws {
        let fixed = try #require(drawnRun(from: try RunPools.walked(QuizRunSamples.firstOpenPlan), as: .replay))
        let endless = try #require(drawnRun(from: try RunPools.walked(QuizRunSamples.endlessPlan), as: .replay))
        #expect(fixed.sessionKind == .replay && fixed.total == 10)
        #expect(endless.sessionKind == .replay && endless.isEndless)
    }

    /// A pool that gives no question starts no run, of either length, and opens no session.
    @Test(arguments: [QuizPlan.Length.fixed(10), .endless])
    func aPoolWithNoQuestionStartsNothing(length: QuizPlan.Length) throws {
        let recorder = RecorderKeepingALog()
        let kind: SessionKind = length == .endless ? .endless : .custom
        #expect(drawnRun(from: try RunPools.empty(.identify, length: length), as: kind, recorder: recorder) == nil)
        #expect(recorder.log.isEmpty)
    }

    /// The recorder is told the session began: what started it, the pool's plan, and the clock's time.
    @Test func theRecorderIsToldTheRunBegan() throws {
        let recorder = RecorderKeepingALog()
        _ = try #require(drawnRun(from: try RunPools.walked(QuizRunSamples.firstOpenPlan), as: .preset(.salim),
                                  recorder: recorder))
        #expect(recorder.log == ["open salim"])
        #expect(recorder.plansOpened == [QuizRunSamples.firstOpenPlan])
        #expect(recorder.datesTold == [QuizRunSamples.nineThirty])
    }

    /// The first question goes on screen with nothing picked or typed, in its own mode.
    @Test(arguments: [
        (QuizType.identify, Submission.parse(picked: [:])), (.produce, .typed(text: "")),
        (.fromMeaning, .choice(picked: [])), (.derived, .choice(picked: [])),
    ])
    func theFirstQuestionGoesOnScreenBlank(quizType: QuizType, blank: Submission) throws {
        let pool = try RunPools.walked(RunPools.firstOpenPlan(quizType, length: .fixed(5)))
        #expect(try #require(drawnRun(from: pool, as: .custom)).submission == blank)
    }

    /// A drill is drawn like any set length, and never shows a word twice: over many drills, five words each.
    @Test func aDrillNeverShowsAWordTwice() throws {
        let pool = try RunPools.walked(RunPools.drillPlan())
        for seed in UInt64(0)..<200 {
            let run = try #require(drawnRun(from: pool, as: .preset(.salim), seed: seed))
            let words = run.questions.compactMap { question -> String? in
                guard case .word(let text, _) = question.prompt else { return nil }
                return text
            }
            #expect(words.count == 5)
            #expect(Set(words).count == 5, "drill \(seed) shows a word twice: \(words)")
        }
    }

    /// A set length that drops a row while it is drawn draws all of it again without the row, so no card asks it.
    /// The redraw starts from an empty window, so a pool of 13 words still gives all 13.
    @Test func aSetLengthThatDropsARowAsksItOnNoCard() throws {
        let pool = try RunPools.voiceNoWordHas(length: .fixed(13), tenses: [.madi])
        let run = try #require(drawnRun(from: pool, as: .custom))
        #expect(run.droppedForSession == [.voice])
        #expect(run.questions.count == 13)
        for question in run.questions {
            guard case .parse(let rows) = question.response else {
                Issue.record("not a parse card")
                return
            }
            #expect(!rows.map(\.axis).contains(.voice))
        }
    }

    /// A row dropped part way through the draw is gone from the cards drawn before the drop too: all of them
    /// are drawn again. In this pool about one draw in 200 finds a word for Voice and the doer, so the first
    /// pass of some seeds asks Voice, then drops it.
    @Test func aRowDroppedPartWayIsAskedOnNoCard() throws {
        let pool = try RunPools.voiceNoWordHas(length: .fixed(4), tenses: [.madi], nasaraEvery: 16_000)
        var droppedAfterAskingIt = 0
        for seed in UInt64(0)..<8 {
            var firstPass = QuestionStream(random: SeededRandomSource(seed: seed))
            var firstCards: [Question] = []
            while firstCards.count < 4, let question = firstPass.next(from: pool) { firstCards.append(question) }
            if firstPass.droppedForSession == [.voice], firstCards.contains(where: asksVoice) {
                droppedAfterAskingIt += 1
            }
            let run = try #require(drawnRun(from: pool, as: .custom, seed: seed))
            #expect(run.questions.count == 4)
            #expect(run.droppedForSession.isEmpty || !run.questions.contains(where: asksVoice), "seed \(seed)")
        }
        #expect(droppedAfterAskingIt > 0)
    }

    /// The same seed starts the same run twice.
    @Test func aSeededRunGivesTheSameQuestionsTwice() throws {
        let pool = try RunPools.walked(QuizRunSamples.firstOpenPlan)
        let first = try #require(drawnRun(from: pool, as: .custom, seed: 21))
        let second = try #require(drawnRun(from: pool, as: .custom, seed: 21))
        #expect(first.questions == second.questions)
    }

    /// The same seed starts the same run twice when a row is dropped, so the draw again takes the same source.
    @Test func aSeededRunThatDropsARowGivesTheSameQuestionsTwice() throws {
        let pool = try RunPools.voiceNoWordHas(length: .fixed(13), tenses: [.madi])
        let first = try #require(drawnRun(from: pool, as: .custom, seed: 22))
        let second = try #require(drawnRun(from: pool, as: .custom, seed: 22))
        #expect(first.droppedForSession == [.voice])
        #expect(first.questions == second.questions)
    }

    /// The same seed starts the same endless run twice, and it goes on the same: the stream it keeps draws from
    /// the source it is handed.
    @Test func aSeededEndlessRunGivesTheSameQuestionsTwice() throws {
        let pool = try RunPools.walked(QuizRunSamples.endlessPlan)
        let first = try #require(drawnRun(from: pool, as: .endless, seed: 23))
        let second = try #require(drawnRun(from: pool, as: .endless, seed: 23))
        for run in [first, second] {
            for _ in 0..<5 {
                QuizRunSamples.answerRight(run)
                run.check()
                run.advance()
            }
        }
        #expect(first.questions.count == 6)
        #expect(first.questions == second.questions)
    }

    /// Drill these again asks the questions given, as they were, saved as such with the pool's plan.
    @Test func askingStartsWithTheQuestionsGiven() throws {
        let questions = [try QuestionSamples.parseCard(), try QuestionSamples.produce()]
        let recorder = RecorderKeepingALog()
        let run = QuizRun.start(asking: questions, from: try QuizRunSamples.pool(QuizRunSamples.firstOpenPlan),
                                recorder: recorder, now: { QuizRunSamples.nineThirty })
        #expect(run.sessionKind == .drillTheMisses)
        #expect(run.questions == questions)
        #expect(run.total == 2)
        #expect(run.currentIndex == 0)
        #expect(run.submission == .parse(picked: [:]))
        #expect(run.answers.isEmpty)
        #expect(run.endedAt == nil)
        guard case .given = run.source else {
            Issue.record("asked questions are not given")
            return
        }
        #expect(recorder.log == ["open drillTheMisses"])
        #expect(recorder.plansOpened == [QuizRunSamples.firstOpenPlan])
        #expect(recorder.datesTold == [QuizRunSamples.nineThirty])
    }

    /// The misses of an endless session keep its plan, and are a set length.
    @Test func theMissesOfAnEndlessSessionKeepItsPlan() throws {
        let run = QuizRun.start(asking: [try QuestionSamples.produce()],
                                from: try QuizRunSamples.pool(QuizRunSamples.endlessPlan),
                                recorder: NoHistoryRecorder(), now: { QuizRunSamples.nineThirty })
        #expect(run.plan.length == .endless)
        #expect(!run.isEndless)
        #expect(run.submission == .typed(text: ""))
    }
}
