// The best day streak: the longest run ever of local days in a row with an answer, by the reader's calendar.

import Foundation
import SarfQuiz
import Testing
@testable import Awzan

@MainActor
@Suite("The best day streak")
struct BestDayStreakTests {
    private let newYork = LocalClock.newYork

    /// One answer of one row at each of these times.
    ///
    /// Used by: the tests below.
    private func history(answeredAt times: [Date]) throws -> HandBuiltHistory {
        let history = try HandBuiltHistory()
        for time in times {
            try history.saveSession(.custom, startedAt: time, answers: [.one(.form, true, at: time)])
        }
        return history
    }

    /// The best streak read in `zone`.
    ///
    /// Used by: the tests below.
    private func best(_ history: HandBuiltHistory, in zone: String) throws -> Int {
        try history.stats(try LocalClock.calendar(zone)).bestDayStreak()
    }

    @Test func noHistoryIsNoStreak() throws {
        #expect(try best(try history(answeredAt: []), in: newYork) == 0)
    }

    @Test func oneDayIsOne() throws {
        #expect(try best(try history(answeredAt: [try LocalClock.time(newYork, 11, 4, 9, 0)]), in: newYork) == 1)
    }

    /// Answers on 1, 2, 3 and 6 Nov: the best is 3, long after it ended.
    @Test func theBestOutlivesTheCurrentStreak() throws {
        let history = try history(answeredAt: [
            try LocalClock.time(newYork, 11, 1, 9, 0),
            try LocalClock.time(newYork, 11, 2, 9, 0),
            try LocalClock.time(newYork, 11, 3, 9, 0),
            try LocalClock.time(newYork, 11, 6, 9, 0),
        ])
        #expect(try best(history, in: newYork) == 3)
        let stats = history.stats(try LocalClock.calendar(newYork))
        #expect(try stats.dayStreak(asOf: try LocalClock.time(newYork, 11, 20, 9, 0)) == 0)
    }

    /// The longest run wins, not the latest: 2 to 5 Oct beats 1 to 2 Nov.
    @Test func theLongestRunWins() throws {
        let history = try history(answeredAt: [
            try LocalClock.time(newYork, 10, 2, 9, 0),
            try LocalClock.time(newYork, 10, 3, 9, 0),
            try LocalClock.time(newYork, 10, 4, 9, 0),
            try LocalClock.time(newYork, 10, 5, 9, 0),
            try LocalClock.time(newYork, 11, 1, 9, 0),
            try LocalClock.time(newYork, 11, 2, 9, 0),
        ])
        #expect(try best(history, in: newYork) == 4)
    }

    /// Noon on 2 Nov and 23:30 on 3 Nov in New York are two days in a row there. In
    /// UTC the second is 04:30 on 4 Nov, so 3 Nov is missed.
    @Test func daysAreTheReadersLocalDays() throws {
        let history = try history(answeredAt: [
            try LocalClock.time(newYork, 11, 2, 12, 0),
            try LocalClock.time(newYork, 11, 3, 23, 30),
        ])
        #expect(try best(history, in: newYork) == 2)
        #expect(try best(history, in: LocalClock.utc) == 1)
    }

    /// 1 Nov 2026 in New York is 25 hours long, as the clocks go back; it is still one day.
    @Test func aDayTheClocksGoBackIsOneDay() throws {
        let history = try history(answeredAt: [
            try LocalClock.time(newYork, 10, 31, 23, 0),
            try LocalClock.time(newYork, 11, 1, 23, 30),
            try LocalClock.time(newYork, 11, 2, 0, 30),
        ])
        #expect(try best(history, in: newYork) == 3)
    }
}
