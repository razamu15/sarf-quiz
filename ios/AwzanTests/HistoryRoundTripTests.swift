// What the writer saves is what the stats count: Home and More after one card, and again after Delete my history.

import Foundation
import SarfQuiz
import SwiftData
import Testing
@testable import Awzan

@MainActor
@Suite("Written, then counted")
struct HistoryRoundTripTests {
    private let container: ModelContainer
    private let history: HistoryService
    private let stats: StatsService
    private let answeredAt: Date
    private let now: Date

    init() throws {
        container = try HistoryContainer.inMemory()
        history = HistoryService(context: container.mainContext)
        stats = StatsService(context: container.mainContext, calendar: try LocalClock.calendar(LocalClock.newYork))
        answeredAt = try LocalClock.time(LocalClock.newYork, 11, 4, 21, 31)
        now = try LocalClock.time(LocalClock.newYork, 11, 4, 21, 45)
    }

    /// One Sound verbs card for تَنْصُرُ, the doer row wrong, saved and closed.
    ///
    /// Used by: the tests below.
    private func playOneCard() throws {
        let session = try history.openSession(.preset(.salim), plan: HistoryContainer.soundVerbsPlan(),
                                              startedAt: answeredAt - 60)
        try history.record(try SampleAnswers.parseAnswer(wrong: [.doer], at: answeredAt), in: session)
        try history.closeSession(session, endedAt: now)
    }

    /// After one card: streak 1, this week 1 question, accuracy 4 of 5 rows, no
    /// weakest row, 1 stored, and the hero is Sound verbs.
    @Test func homeAndMoreAfterOneCard() throws {
        try playOneCard()
        #expect(try stats.dayStreak(asOf: now) == 1)
        #expect(try stats.questionsThisWeek(asOf: now) == 1)
        #expect(try stats.overallAccuracy() == Accuracy(correct: 4, answered: 5))
        #expect(try stats.weakestCategory(minimumAnswers: 20) == nil)
        #expect(try stats.lastDrillPreset() == .salim)
        #expect(try stats.storedQuestionCount() == 1)
    }

    /// After Delete my history every number is back to a fresh install's, with nothing cached to clear.
    @Test func homeAndMoreAfterDeletingHistory() throws {
        try playOneCard()
        try history.deleteAllHistory()
        #expect(try stats.dayStreak(asOf: now) == 0)
        #expect(try stats.questionsThisWeek(asOf: now) == 0)
        #expect(try stats.overallAccuracy() == nil)
        #expect(try stats.weakestCategory(minimumAnswers: 20) == nil)
        #expect(try stats.lastDrillPreset() == nil)
        #expect(try stats.storedQuestionCount() == 0)
    }

    /// A session opened and quit before its first answer changes no number.
    @Test func aSessionWithNoAnswersChangesNothing() throws {
        let session = try history.openSession(.preset(.mazeed), plan: HistoryContainer.soundVerbsPlan(),
                                              startedAt: answeredAt)
        try history.closeSession(session, endedAt: now)
        #expect(try stats.lastDrillPreset() == nil)
        #expect(try stats.storedQuestionCount() == 0)
        #expect(try stats.overallAccuracy() == nil)
    }
}
