// The answer field's last write, as it lets go of the keyboard after Check, Quit or End quiz: it changes nothing and stops nothing.

import Foundation
import SarfQuiz
import Testing
@testable import Awzan

/// How many times a test's cover was taken down.
///
/// Used by: coverOnWriteTheWord(_:), and the tests below.
@MainActor
private final class CoverCloses {
    var count = 0
}

/// A quiz cover on a Write the word run drawn from Practice's first-open verbs, as
/// Practice's Start opens one, with the model the Quiz screen makes of it.
///
/// Used by: the tests below.
@MainActor
private func coverOnWriteTheWord(_ length: QuizPlan.Length, closes: CoverCloses) throws -> (QuizCover, QuizModel) {
    let run = try QuizModelRuns.drawn(.produce, length: length)
    let starter = QuizRunStarter(makeRecorder: { NoHistoryRecorder() }, random: SeededRandomSource(seed: 1),
                                 now: { QuizModelRuns.nineThirty })
    let cover = QuizCover(run: run, starter: starter, closeCover: { closes.count += 1 })
    return (cover, QuizModel(run: run, doerRowName: .pronoun))
}

/// The field writes its text once more as it lets go of the keyboard: when the cover is taken down, and when the
/// Quiz screen gives way to Results. Each of these tests ends or checks the run as the screen does, then sends
/// that write, and the run must be as it was.
@Suite("The answer field's last write, after Check or the end") @MainActor
struct QuizModelFieldLetGoTests {
    /// ✕ with nothing answered: the run ends and the cover closes at once, with the keyboard still up. The field
    /// then writes what it holds, empty or half a word, and nothing changes.
    @Test(arguments: ["", "يَنْصُ"])
    func quitWithTheKeyboardUp(typed: String) throws {
        let closes = CoverCloses()
        let (cover, model) = try coverOnWriteTheWord(.fixed(5), closes: closes)
        model.enterText(typed)
        cover.quit()
        model.enterText(typed)

        #expect(closes.count == 1)
        #expect(model.run.endedAt == QuizModelRuns.nineThirty)
        #expect(model.run.submission == .typed(text: typed))
        #expect(model.run.answers.isEmpty)
    }

    /// A word typed and checked: a write from the field after Check leaves the graded answer as it was. ✕ and
    /// Quit then end the run and show Results, and a write after that does nothing either.
    @Test func checkThenQuit() throws {
        let closes = CoverCloses()
        let (cover, model) = try coverOnWriteTheWord(.fixed(5), closes: closes)
        QuizModelAnswers.right(model)
        let typed = model.run.submission
        guard case .typed(let text) = typed else { Issue.record("not a typed question"); return }
        let answer = try #require(model.run.currentAnswer)

        model.enterText(text)
        #expect(model.run.submission == typed)
        #expect(model.run.answers == [answer])

        cover.quit()
        model.enterText(text)
        // Something was answered, so Quit shows Results rather than closing.
        #expect(closes.count == 0)
        #expect(model.run.submission == typed)
        #expect(model.run.answers == [answer])
    }

    /// One answered, then a word half typed on the next with the keyboard up, then ✕ and Quit: the first answer
    /// stays, and the half word is never typed into the ended run.
    @Test func quitOnTheNextQuestionWithAWordTyped() throws {
        let closes = CoverCloses()
        let (cover, model) = try coverOnWriteTheWord(.fixed(5), closes: closes)
        QuizModelAnswers.right(model)
        model.advance()
        model.enterText("يَنْ")
        cover.quit()
        model.enterText("يَنْ")

        #expect(closes.count == 0)
        #expect(model.run.answers.count == 1)
        #expect(model.run.submission == .typed(text: "يَنْ"))
    }

    /// End quiz on an endless run, a word half typed on the question after one answered: Results takes the
    /// cover's page, the Quiz screen goes with the keyboard up, and the field's last write changes nothing.
    @Test func endQuizOnAnEndlessRunWithAWordTyped() throws {
        let closes = CoverCloses()
        let (cover, model) = try coverOnWriteTheWord(.endless, closes: closes)
        QuizModelAnswers.right(model)
        model.advance()
        model.enterText("يَنْ")
        cover.finish()
        model.enterText("يَنْ")

        guard case .results(let shown) = cover.page else { Issue.record("Results is not showing"); return }
        #expect(shown === model.run)
        #expect(closes.count == 0)
        #expect(model.run.answers.count == 1)
        #expect(model.run.submission == .typed(text: "يَنْ"))
    }

    /// While the question is open, the keyboard can go with a scroll: the field writes the same text back, and
    /// typing goes on from it.
    @Test func whileTheQuestionIsOpenTheWriteStillTypes() throws {
        let (_, model) = try coverOnWriteTheWord(.fixed(5), closes: CoverCloses())
        model.enterText("يَنْ")
        model.enterText("يَنْ")
        #expect(model.run.submission == .typed(text: "يَنْ"))
        model.enterText("يَنْصُرَ")
        #expect(model.run.submission == .typed(text: "يَنْصُرَ"))
        #expect(model.checkButton == .enabled)
    }
}
