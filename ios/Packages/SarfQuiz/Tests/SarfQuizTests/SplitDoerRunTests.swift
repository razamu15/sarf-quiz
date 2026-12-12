// A session that asks the doer by gender, person and number: every card of it, endless or not, and its replays.

import Foundation
import SarfCore
import Testing
@testable import SarfQuiz

private typealias Samples = SplitDoerSamples

/// A starter that keeps no history, draws from seed 7 and reads 09:30.
///
/// Used by: the tests below.
private func starter() -> QuizRunStarter {
    QuizRunStarter(makeRecorder: { NoHistoryRecorder() }, random: SeededRandomSource(seed: 7),
                   now: { QuizCoverSamples.nineThirty })
}

/// Every row axis of every card.
///
/// Used by: the tests below.
@MainActor
private func axes(of run: QuizRun) -> [[ParseAxis]] {
    run.questions.map { (parseRows(of: $0) ?? []).map(\.axis) }
}

/// Answers the card on screen with its right picks but for a wrong Gender, and checks it.
///
/// Used by: the tests below.
@MainActor
private func missGender(_ run: QuizRun) throws {
    let rows = try #require(parseRows(of: run.currentQuestion))
    for (axis, keys) in rightPicks(for: rows) where axis != .gender {
        for key in keys { run.pick(key, in: axis) }
    }
    let gender = try #require(rows.first { $0.axis == .gender })
    let wrong = try #require(gender.options.first { !$0.isCorrect } ?? gender.options.first)
    run.pick(wrong.key, in: .gender)
    run.check()
}

@Suite("A session with the doer split") @MainActor
struct SplitDoerRunTests {
    /// Every card of a set length asks the three in the doer's place, and the run says how it asks.
    @Test func everyCardOfASetLengthAsksTheThree() throws {
        let pool = try Samples.pool(Samples.firstOpen)
        let run = try #require(starter().start(drawingFrom: pool, as: .custom, doerQuestionStyle: .genderPersonNumber))
        #expect(run.doerQuestionStyle == .genderPersonNumber)
        #expect(run.questions.count == 10)
        #expect(axes(of: run).allSatisfy { $0 == [.form, .tense, .gender, .person, .number] })
    }

    /// The same start asking by pronoun is the run the app has always started from these numbers.
    @Test func askingByPronounIsTheRunWithNoStyle() throws {
        let pool = try Samples.pool(Samples.firstOpen)
        let byPronoun = try #require(starter().start(drawingFrom: pool, as: .custom, doerQuestionStyle: .pronoun))
        let unnamed = try #require(QuizRun.start(drawingFrom: pool, as: .custom, recorder: NoHistoryRecorder(),
                                                 random: SeededRandomSource(seed: 7),
                                                 now: { QuizCoverSamples.nineThirty }))
        #expect(byPronoun.questions == unnamed.questions)
        #expect(axes(of: byPronoun).allSatisfy { $0 == [.form, .tense, .doer] })
    }

    /// An endless run's next card, drawn after Check, asks the same way.
    @Test func anEndlessRunsNextCardAsksTheSameWay() throws {
        let plan = QuizPlan(quizType: .identify, tenses: [.madi, .mudari], voices: [.malum], moods: [.raf],
                            forms: [.i, .ii, .x], verbTypes: [.salim], derivedNounTypes: Set(DerivedNounType.allCases), length: .endless)
        let run = try #require(starter().start(drawingFrom: try Samples.pool(plan), as: .endless,
                                               doerQuestionStyle: .genderPersonNumber))
        try missGender(run)
        #expect(run.hasNext)
        #expect(axes(of: run).allSatisfy { $0 == [.form, .tense, .gender, .person, .number] })
    }

    /// Same setup again asks as the run did, and so does Drill these again.
    @Test func aReplayAndADrillOfTheMissesAskTheSameWay() throws {
        let pool = try Samples.pool(QuizPlan(
            quizType: .identify, tenses: [.madi, .mudari], voices: [.malum], moods: [.raf], forms: [.i, .ii, .x],
            verbTypes: [.salim], derivedNounTypes: Set(DerivedNounType.allCases), length: .fixed(2)))
        let starter = starter()
        let run = try #require(starter.start(drawingFrom: pool, as: .custom, doerQuestionStyle: .genderPersonNumber))
        let cover = QuizCover(run: run, starter: starter, closeCover: {})
        try missGender(run)
        run.advance()
        try missGender(run)
        cover.finish()

        #expect(cover.sameSetupAgain())
        #expect(cover.run.sessionKind == .replay)
        #expect(cover.run.doerQuestionStyle == .genderPersonNumber)
        #expect(axes(of: cover.run).allSatisfy { $0 == [.form, .tense, .gender, .person, .number] })

        try missGender(cover.run)
        cover.run.advance()
        try missGender(cover.run)
        cover.finish()
        cover.drillAgain(cover.run.answers.filter { !$0.isCorrect }.map(\.question))
        #expect(cover.run.sessionKind == .drillTheMisses)
        #expect(cover.run.doerQuestionStyle == .genderPersonNumber)
    }

    /// A miss on Gender is a wrong verdict in its own category. The card is فَتَحْتُ, answered masculine alone,
    /// and أَنَا carries no sign of gender, so the tip says both genders are right.
    @Test func aMissOnGenderCountsAsGenderAndShowsItsTip() throws {
        let pool = try Samples.pool(Samples.firstOpen)
        let run = try #require(starter().start(drawingFrom: pool, as: .custom, doerQuestionStyle: .genderPersonNumber))
        try missGender(run)
        let answer = try #require(run.currentAnswer)
        #expect(answer.question.prompt == .word(text: "فَتَحْتُ", gloss: "to open"))
        #expect(answer.verdicts.filter { !$0.isCorrect }.map(\.category) == [.gender])
        #expect(Tip.forEachMissedRow(of: answer).map(\.tip) == [.genderFirstPersonIsBoth])
    }
}
