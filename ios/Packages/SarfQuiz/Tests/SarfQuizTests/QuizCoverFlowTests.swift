// The quiz cover from Start to Done: each intent ends the run, moves the page or closes the cover, and each run's recorder hears it.

import Foundation
import SarfCore
import Testing
@testable import SarfQuiz

/// What a flow test watches: every recorder its starter made, in order, and how
/// many times the cover closed.
///
/// Used by: QuizCoverFlowTests.
@MainActor
private final class CoverWatch {
    private(set) var recorders: [RecorderKeepingALog] = []
    private(set) var closes = 0

    /// A starter whose runs each get a new logging recorder, kept here; seed 7, 09:30.
    var starter: QuizRunStarter {
        QuizRunStarter(makeRecorder: { [self] in
            let recorder = RecorderKeepingALog()
            recorders.append(recorder)
            return recorder
        }, random: SeededRandomSource(seed: 7), now: { QuizCoverSamples.nineThirty })
    }

    /// A cover on the quiz page of a Write the word run drawn from Practice's
    /// first-open verbs, as `sessionKind`, its closes counted here.
    func cover(_ length: QuizPlan.Length, as sessionKind: SessionKind) throws -> QuizCover {
        let plan = QuizPlan(quizType: .produce, tenses: [.madi, .mudari], voices: [.malum], moods: [.raf],
                            forms: [.i, .ii, .x], verbTypes: [.salim], derivedNounTypes: Set(DerivedNounType.allCases), length: length)
        let run = try #require(starter.start(drawingFrom: try RunPools.walked(plan), as: sessionKind))
        return QuizCover(run: run, starter: starter, closeCover: { [self] in closes += 1 })
    }

    /// The log of the recorder made `index`th, counted from 0.
    func log(_ index: Int) -> [String] { recorders[index].log }
}

/// Answers the typed question on screen with a word, right or wrong, as Check does.
@MainActor
private func answer(_ run: QuizRun) {
    run.enterText("نَصَرَ")
    run.check()
}

@Suite("The quiz cover from Start to Done") @MainActor
struct QuizCoverFlowTests {
    /// See results after the last answer: the run ends and Results shows that same run. The cover stays up.
    @Test func seeResultsShowsResultsOfTheSameRun() throws {
        let watch = CoverWatch()
        let cover = try watch.cover(.fixed(2), as: .custom)
        let run = cover.run
        answer(run)
        run.advance()
        answer(run)
        cover.finish()
        guard case .results(let shown) = cover.page else { Issue.record("Results is not showing"); return }
        #expect(shown === run)
        #expect(run.ending == .finished)
        #expect(run.endedAt == QuizCoverSamples.nineThirty)
        #expect(watch.closes == 0)
        #expect(watch.log(0) == ["open custom", "record produce", "record produce", "close"])
    }

    /// End quiz with answers: Results, with the count served.
    @Test func endingAnEndlessRunWithAnswersShowsResults() throws {
        let watch = CoverWatch()
        let cover = try watch.cover(.endless, as: .endless)
        let run = cover.run
        answer(run)
        cover.finish()
        guard case .results(let shown) = cover.page else { Issue.record("Results is not showing"); return }
        #expect(shown === run)
        #expect(run.score.answered == 1)
        #expect(watch.closes == 0)
    }

    /// End quiz with nothing answered: straight out, and the recorder keeps nothing but the close.
    @Test func endingAnEndlessRunWithNothingAnsweredClosesTheCover() throws {
        let watch = CoverWatch()
        let cover = try watch.cover(.endless, as: .endless)
        cover.finish()
        #expect(watch.closes == 1)
        #expect(cover.run.endedAt == QuizCoverSamples.nineThirty)
        #expect(watch.log(0) == ["open endless", "close"])
    }

    /// ✕ then Quit, with a question still to come: the run ends as quit, its answer kept, and Results
    /// shows what was answered.
    @Test func quitWithAnAnswerShowsResults() throws {
        let watch = CoverWatch()
        let cover = try watch.cover(.fixed(2), as: .custom)
        answer(cover.run)
        cover.quit()
        guard case .results(let run) = cover.page else { Issue.record("Results is not showing"); return }
        #expect(run === cover.run)
        #expect(run.ending == .quit)
        #expect(watch.closes == 0)
        #expect(cover.run.endedAt == QuizCoverSamples.nineThirty)
        #expect(watch.log(0) == ["open custom", "record produce", "close"])
    }

    /// ✕ with nothing answered: the run ends as quit and the cover closes, with no Results to show.
    @Test func quitWithNothingAnsweredClosesTheCover() throws {
        let watch = CoverWatch()
        let cover = try watch.cover(.fixed(2), as: .custom)
        cover.quit()
        #expect(cover.run.ending == .quit)
        #expect(watch.closes == 1)
    }

    /// Done closes the cover. The run ended when Results appeared, so its recorder hears nothing more.
    @Test func doneClosesResultsAndTellsTheRecorderNothingMore() throws {
        let watch = CoverWatch()
        let cover = try watch.cover(.fixed(1), as: .custom)
        answer(cover.run)
        cover.finish()
        let logAtResults = watch.log(0)
        cover.close()
        #expect(watch.closes == 1)
        #expect(watch.log(0) == logAtResults)
    }

    /// Same setup again keeps the cover up, with a new run of the same plan saved as a replay. A quit
    /// then closes the replay's session in its own recorder, and shows its Results.
    @Test func sameSetupAgainKeepsTheCoverWithANewRun() throws {
        let watch = CoverWatch()
        let cover = try watch.cover(.fixed(1), as: .custom)
        let first = cover.run
        answer(first)
        cover.finish()
        let id = cover.id

        #expect(cover.sameSetupAgain())
        guard case .quiz(let replay) = cover.page else { Issue.record("the quiz is not showing"); return }
        #expect(cover.id == id)
        #expect(replay !== first)
        #expect(replay.sessionKind == .replay)
        #expect(replay.plan == first.plan)

        answer(replay)
        cover.quit()
        #expect(watch.closes == 0)
        #expect(watch.log(0) == ["open custom", "record produce", "close"])
        #expect(watch.log(1) == ["open replay", "record produce", "close"])
    }

    /// An endless run's replay is endless too.
    @Test func anEndlessRunsReplayIsEndless() throws {
        let watch = CoverWatch()
        let cover = try watch.cover(.endless, as: .endless)
        answer(cover.run)
        cover.finish()
        #expect(cover.sameSetupAgain())
        #expect(cover.run.isEndless)
        #expect(cover.run.sessionKind == .replay)
    }

    /// A pool that gives no question this time: false, and Results stays as it was.
    @Test func sameSetupAgainThatGivesNothingStaysOnResults() throws {
        let watch = CoverWatch()
        let ended = QuizRun(
            sessionKind: .custom, pool: try RunPools.empty(.identify, length: .fixed(5)), source: .given,
            questions: [try QuestionSamples.parseCard()], currentIndex: 0, submission: .parse(picked: [:]),
            answers: try QuizCoverSamples.runEnded().answers, endedAt: QuizCoverSamples.nineThirty,
            recorder: NoHistoryRecorder(), now: { QuizCoverSamples.nineThirty })
        let cover = QuizCover(page: .results(ended), starter: watch.starter, closeCover: {})

        #expect(!cover.sameSetupAgain())
        guard case .results(let shown) = cover.page else { Issue.record("Results is not showing"); return }
        #expect(shown === ended)
    }

    /// Drill these again asks exactly the questions given, in order, as drillTheMisses, from the same
    /// plan, in the same cover.
    @Test func drillAgainAsksTheMissesAsTheyWere() throws {
        let watch = CoverWatch()
        let cover = try watch.cover(.fixed(2), as: .custom)
        let first = cover.run
        answer(first)
        first.advance()
        answer(first)
        cover.finish()
        let id = cover.id
        let misses = first.questions.reversed().map(\.self)

        cover.drillAgain(misses)
        guard case .quiz(let drill) = cover.page else { Issue.record("the quiz is not showing"); return }
        #expect(cover.id == id)
        #expect(drill.questions == misses)
        #expect(drill.sessionKind == .drillTheMisses)
        #expect(drill.plan == first.plan)
        #expect(watch.log(1) == ["open drillTheMisses"])
    }
}
