// The day streak: local days in a row with an answer, counted back from today, by the reader's calendar.

import Foundation
import SarfQuiz
import Testing
@testable import Awzan

@MainActor
@Suite("The day streak")
struct DayStreakTests {
    private let newYork = LocalClock.newYork

    /// One answer, a parse card with the doer row wrong, at each of these times.
    ///
    /// Used by: the tests below.
    private func history(answeredAt times: [Date]) throws -> HandBuiltHistory {
        let history = try HandBuiltHistory()
        for time in times {
            try history.saveSession(.custom, startedAt: time, answers: [.parseCard(at: time, wrong: [.doer])])
        }
        return history
    }

    /// The streak read in `zone` at `now`.
    ///
    /// Used by: the tests below.
    private func streak(_ history: HandBuiltHistory, in zone: String, asOf now: Date) throws -> Int {
        try history.stats(try LocalClock.calendar(zone)).dayStreak(asOf: now)
    }

    @Test func noHistoryIsNoStreak() throws {
        let now = try LocalClock.time(newYork, 11, 4, 12, 0)
        #expect(try streak(try history(answeredAt: []), in: newYork, asOf: now) == 0)
    }

    /// Answers on 2, 3 and 4 Nov, read on 4 Nov.
    @Test func threeDaysInARowEndingToday() throws {
        let history = try history(answeredAt: [
            try LocalClock.time(newYork, 11, 2, 9, 0),
            try LocalClock.time(newYork, 11, 3, 18, 0),
            try LocalClock.time(newYork, 11, 4, 8, 0),
        ])
        #expect(try streak(history, in: newYork, asOf: try LocalClock.time(newYork, 11, 4, 12, 0)) == 3)
    }

    /// Two answers on one day are one day.
    @Test func twoAnswersOnOneDayAreOneDay() throws {
        let history = try history(answeredAt: [
            try LocalClock.time(newYork, 11, 4, 8, 0),
            try LocalClock.time(newYork, 11, 4, 20, 0),
        ])
        #expect(try streak(history, in: newYork, asOf: try LocalClock.time(newYork, 11, 4, 21, 0)) == 1)
    }

    /// Nothing yet today: yesterday's streak stands.
    @Test func todayWithNoneYetDoesNotBreakIt() throws {
        let history = try history(answeredAt: [
            try LocalClock.time(newYork, 11, 2, 9, 0),
            try LocalClock.time(newYork, 11, 3, 9, 0),
        ])
        #expect(try streak(history, in: newYork, asOf: try LocalClock.time(newYork, 11, 4, 23, 59)) == 2)
    }

    /// Answers on 1, 3 and 4 Nov: the missed 2 Nov ends it.
    @Test func aMissedDayEndsIt() throws {
        let history = try history(answeredAt: [
            try LocalClock.time(newYork, 11, 1, 9, 0),
            try LocalClock.time(newYork, 11, 3, 9, 0),
            try LocalClock.time(newYork, 11, 4, 9, 0),
        ])
        #expect(try streak(history, in: newYork, asOf: try LocalClock.time(newYork, 11, 4, 12, 0)) == 2)
    }

    /// Neither today nor yesterday: no streak, however long the one before was.
    @Test func neitherTodayNorYesterdayIsNoStreak() throws {
        let history = try history(answeredAt: [
            try LocalClock.time(newYork, 11, 1, 9, 0),
            try LocalClock.time(newYork, 11, 2, 9, 0),
        ])
        #expect(try streak(history, in: newYork, asOf: try LocalClock.time(newYork, 11, 4, 0, 1)) == 0)
    }

    /// An answer later than now is not today's.
    @Test func anAnswerAfterTodayIsNotCounted() throws {
        let history = try history(answeredAt: [try LocalClock.time(newYork, 11, 5, 9, 0)])
        #expect(try streak(history, in: newYork, asOf: try LocalClock.time(newYork, 11, 4, 12, 0)) == 0)
    }

    /// 450 days in a row are 450: there is no upper limit.
    @Test func aStreakHasNoUpperLimit() throws {
        let calendar = try LocalClock.calendar(newYork)
        let now = try LocalClock.time(newYork, 11, 4, 12, 0)
        let days = try (0..<450).map { try #require(calendar.date(byAdding: .day, value: -$0, to: now)) }
        let history = try HandBuiltHistory()
        try history.saveSession(.endless, startedAt: days.last!, answers: days.map { .one(.form, true, at: $0) })
        #expect(try streak(history, in: newYork, asOf: now) == 450)
    }

    // MARK: The local day

    /// A second before local midnight and the midnight itself are two days.
    @Test func localMidnightStartsTheNextDay() throws {
        let history = try history(answeredAt: [
            try LocalClock.time(newYork, 11, 3, 23, 59, 59),
            try LocalClock.time(newYork, 11, 4, 0, 0, 0),
        ])
        #expect(try streak(history, in: newYork, asOf: try LocalClock.time(newYork, 11, 4, 0, 0, 1)) == 2)
    }

    /// 23:30 on 3 Nov in New York is 04:30 on 4 Nov in UTC. Read in New York it is
    /// 3 Nov's, so on 5 Nov the streak is gone; filed under the UTC day it would
    /// still stand.
    @Test func anEveningAnswerWestOfUTCKeepsItsLocalDay() throws {
        let evening = try LocalClock.time(newYork, 11, 3, 23, 30)
        #expect(evening == (try LocalClock.time(LocalClock.utc, 11, 4, 4, 30)))
        let history = try history(answeredAt: [evening])
        let nextNoon = try LocalClock.time(newYork, 11, 4, 12, 0)
        let noonAfter = try LocalClock.time(newYork, 11, 5, 12, 0)

        #expect(try streak(history, in: newYork, asOf: nextNoon) == 1)
        #expect(try streak(history, in: newYork, asOf: noonAfter) == 0)
        #expect(try streak(history, in: LocalClock.utc, asOf: noonAfter) == 1)
    }

    /// The day is the reader's: answers at noon on 2 Nov and 23:30 on 3 Nov in New
    /// York, then a flight to London, where 23:30 is 04:30 on 4 Nov. Read on 5 Nov,
    /// London counts 4 Nov as yesterday; New York counts nothing since 3 Nov.
    @Test func theSameAnswersReadInAnotherTimeZone() throws {
        let history = try history(answeredAt: [
            try LocalClock.time(newYork, 11, 2, 12, 0),
            try LocalClock.time(newYork, 11, 3, 23, 30),
        ])
        let now = try LocalClock.time(LocalClock.london, 11, 5, 12, 0)
        #expect(try streak(history, in: LocalClock.london, asOf: now) == 1)
        #expect(try streak(history, in: newYork, asOf: now) == 0)
        #expect(try streak(history, in: newYork, asOf: try LocalClock.time(newYork, 11, 4, 12, 0)) == 2)
    }

    /// 1 Nov 2026 in New York is 25 hours long, as the clocks go back: read late
    /// that night, 24 hours before is still 1 Nov, but the day before is 31 Oct.
    @Test func aDayTheClocksGoBackIsOneDay() throws {
        let history = try history(answeredAt: [
            try LocalClock.time(newYork, 10, 31, 23, 0),
            try LocalClock.time(newYork, 11, 1, 23, 30),
        ])
        #expect(try streak(history, in: newYork, asOf: try LocalClock.time(newYork, 11, 1, 23, 45)) == 2)
    }

    /// 8 Mar 2026 in New York is 23 hours long, as the clocks go forward: read just
    /// after midnight on 9 Mar, 24 hours before is 7 Mar, but the day before is 8 Mar.
    @Test func aDayTheClocksGoForwardIsOneDay() throws {
        let history = try history(answeredAt: [
            try LocalClock.time(newYork, 3, 7, 23, 30),
            try LocalClock.time(newYork, 3, 8, 23, 30),
            try LocalClock.time(newYork, 3, 9, 0, 30),
        ])
        #expect(try streak(history, in: newYork, asOf: try LocalClock.time(newYork, 3, 9, 0, 45)) == 3)
    }
}
