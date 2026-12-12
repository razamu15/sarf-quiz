// Resetting the stats also clears the common mistakes: they count only answers given at or after the reset's date, on confirming and on every later load, and the reset button shows for a mistake alone.

import Foundation
import SarfQuiz
import SwiftData
import Testing
@testable import Awzan

@MainActor
@Suite("Stats model, resetting the mistakes")
struct StatsModelResetMistakesTests {
    private let now = StatsRig.now

    /// Six questions with a mistake around the reset's date, in the history's own order:
    /// doer before, tense before, one unreadable before, doer exactly at it, tense after, one unreadable after.
    ///
    /// Used by: the tests below.
    private func playAroundTheReset(_ history: RecordedHistory) throws {
        let answers = try [
            SampleAnswers.parseAnswer(wrong: [.doer], at: now - 120),
            SampleAnswers.parseAnswer(wrong: [.tense], at: now - 60),
            SampleAnswers.parseAnswer(wrong: [.doer], at: now),
            SampleAnswers.parseAnswer(wrong: [.tense], at: now + 60),
        ]
        let session = try history.play(.custom, plan: HistoryContainer.practicePlan(), startedAt: now - 120,
                                       answers: answers, endedAt: now + 120)
        try history.addUnreadableAnswer(to: session, verdicts: [(.doer, false)], at: now - 30)
        try history.addUnreadableAnswer(to: session, verdicts: [(.doer, false)], at: now + 90)
    }

    private func counts(_ figures: StatsModel.Figures) -> [JudgementCategory: Int] {
        Dictionary(uniqueKeysWithValues: figures.mistakes.pairCounts.map { ($0.confusionPair.category, $0.count) })
    }

    @Test func withoutAResetEveryMistakeCounts() async throws {
        let history = try RecordedHistory()
        try playAroundTheReset(history)
        let rig = try StatsRig(container: history.container)
        await rig.model.reload()
        let figures = try rig.figures()
        #expect(counts(figures) == [.doer: 2, .tense: 2])
        #expect(figures.mistakeQuestionsRead == 6)
        #expect(figures.mistakes.unreadableQuestionCount == 2)
    }

    /// An answer given exactly at the reset counts; one before it does not. The unreadable
    /// count and the questions read describe the same counted set.
    @Test func confirmingCountsTheMistakesFromTheResetsDateWithoutReadingAgain() async throws {
        let history = try RecordedHistory()
        try playAroundTheReset(history)
        let rig = try StatsRig(container: history.container)
        await rig.model.reload()

        rig.model.confirmResetWeakSpots()
        let figures = try rig.figures()
        #expect(counts(figures) == [.doer: 1, .tense: 1])
        #expect(figures.mistakeQuestionsRead == 3)
        #expect(figures.mistakes.unreadableQuestionCount == 1)
        #expect(rig.log.reads == 1)
    }

    /// A fresh load with the date already stored, as after a relaunch, counts the same.
    @Test func aLaterLoadCountsTheSameFromTheStoredDate() async throws {
        let history = try RecordedHistory()
        try playAroundTheReset(history)
        let rig = try StatsRig(container: history.container)
        await rig.model.reload()
        rig.model.confirmResetWeakSpots()
        let confirmed = try rig.figures()

        await rig.model.reload()
        let reloaded = try rig.figures()
        #expect(reloaded.mistakes == confirmed.mistakes)
        #expect(reloaded.mistakeQuestionsRead == confirmed.mistakeQuestionsRead)
        #expect(reloaded.countedFrom == now)
    }

    @Test func aResetWithNothingAnsweredSinceLeavesNoMistakeAndSaysSo() async throws {
        let history = try RecordedHistory()
        try history.play(.custom, plan: HistoryContainer.practicePlan(), startedAt: now - 120,
                         answers: [SampleAnswers.parseAnswer(wrong: [.doer], at: now - 60)], endedAt: now - 30)
        let rig = try StatsRig(container: history.container)
        await rig.model.reload()
        #expect(try rig.figures().mistakesEmptyLine == nil)
        rig.model.confirmResetWeakSpots()
        let figures = try rig.figures()
        #expect(figures.mistakes.pairCounts.isEmpty)
        #expect(figures.mistakesEmptyLine == "No mistakes since the reset.")
        #expect(figures.mistakeQuestionsRead == 0)
        #expect(figures.mistakesWindowLine == nil)
    }

    // MARK: The button

    /// One wrong answer is a mistake but no weak spot, which needs ten answers in a form.
    @Test func theResetButtonShowsForAMistakeAloneAndDrillTheseNowDoesNot() async throws {
        let history = try RecordedHistory()
        try history.play(.custom, plan: HistoryContainer.practicePlan(), startedAt: now - 120,
                         answers: [SampleAnswers.parseAnswer(wrong: [.doer], at: now - 60)], endedAt: now - 30)
        let rig = try StatsRig(container: history.container)
        await rig.model.reload()
        let figures = try rig.figures()
        #expect(figures.weakSpots.rows.isEmpty)
        #expect(!figures.mistakes.pairCounts.isEmpty)
        #expect(figures.offersReset)
        #expect(rig.model.worstSpotDrill == nil)
    }

    @Test func theResetButtonGoesWhenNothingIsLeftToClear() async throws {
        let history = try RecordedHistory()
        try history.play(.custom, plan: HistoryContainer.practicePlan(), startedAt: now - 120,
                         answers: [SampleAnswers.parseAnswer(wrong: [], at: now - 60)], endedAt: now - 30)
        let rig = try StatsRig(container: history.container)
        await rig.model.reload()
        #expect(try !rig.figures().offersReset)
    }

    @Test func theResetButtonShowsForAWeakSpotAlone() async throws {
        let history = try HandBuiltHistory()
        try history.saveRows(HandBuiltRow.tally(try SampleWords.wrote(.ii), .identify, .voice, correct: 1, of: 10,
                                                at: now - 60),
                             startedAt: now - 60)
        let rig = try StatsRig(container: history.container)
        await rig.model.reload()
        let figures = try rig.figures()
        #expect(!figures.weakSpots.rows.isEmpty)
        #expect(figures.offersReset)
    }
}
