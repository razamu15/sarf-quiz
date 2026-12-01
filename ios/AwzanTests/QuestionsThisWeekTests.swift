// This week: the questions answered on today's local day or the six before it, by the reader's calendar.

import Foundation
import SarfQuiz
import Testing
@testable import Awzan

@MainActor
@Suite("This week")
struct QuestionsThisWeekTests {
    private let newYork = LocalClock.newYork

    /// One question of one row at each of these times.
    ///
    /// Used by: the tests below.
    private func history(answeredAt times: [Date]) throws -> HandBuiltHistory {
        let history = try HandBuiltHistory()
        try history.saveSession(.custom, startedAt: times.first ?? HistoryContainer.answeredAt,
                                answers: times.map { .one(.produce, true, at: $0) })
        return history
    }

    /// The week read in `zone` at `now`.
    ///
    /// Used by: the tests below.
    private func week(_ history: HandBuiltHistory, in zone: String, asOf now: Date) throws -> Int {
        try history.stats(try LocalClock.calendar(zone)).questionsThisWeek(asOf: now)
    }

    @Test func noHistoryIsNoQuestions() throws {
        #expect(try week(try HandBuiltHistory(), in: newYork, asOf: try LocalClock.time(newYork, 11, 4, 12, 0)) == 0)
    }

    /// Read on 4 Nov, the week runs from 29 Oct at midnight to the end of 4 Nov.
    @Test func todayAndTheSixDaysBefore() throws {
        let history = try history(answeredAt: [
            try LocalClock.time(newYork, 10, 28, 23, 59, 59),
            try LocalClock.time(newYork, 10, 29, 0, 0, 0),
            try LocalClock.time(newYork, 11, 2, 12, 0),
            try LocalClock.time(newYork, 11, 4, 23, 59, 59),
            try LocalClock.time(newYork, 11, 5, 0, 0, 0),
        ])
        #expect(try week(history, in: newYork, asOf: try LocalClock.time(newYork, 11, 4, 12, 0)) == 3)
    }

    /// A parse card is five rows and one question, so two cards are two questions this week.
    @Test func aParseCardIsOne() throws {
        let history = try HandBuiltHistory()
        let time = try LocalClock.time(newYork, 11, 4, 9, 0)
        try history.saveSession(.preset(.salim), startedAt: time, answers: [
            .parseCard(at: time, wrong: [.doer]), .parseCard(at: time + 30),
        ])
        #expect(try week(history, in: newYork, asOf: try LocalClock.time(newYork, 11, 4, 12, 0)) == 2)
    }

    /// The clocks went back on 1 Nov, so this week is 169 hours long: 00:30 on
    /// 29 Oct is in it, though 168 hours before the end of 4 Nov is 01:00.
    @Test func aWeekWithAClockChangeIsSevenWholeDays() throws {
        let history = try history(answeredAt: [try LocalClock.time(newYork, 10, 29, 0, 30)])
        #expect(try week(history, in: newYork, asOf: try LocalClock.time(newYork, 11, 4, 23, 0)) == 1)
    }

    /// 23:30 on 28 Oct in New York is 03:30 on 29 Oct in London. Read on 4 Nov, it
    /// is in London's week and not in New York's.
    @Test func theWeekIsTheReadersLocalDays() throws {
        let history = try history(answeredAt: [try LocalClock.time(newYork, 10, 28, 23, 30)])
        let now = try LocalClock.time(LocalClock.london, 11, 4, 18, 0)
        #expect(try week(history, in: LocalClock.london, asOf: now) == 1)
        #expect(try week(history, in: newYork, asOf: now) == 0)
    }
}
