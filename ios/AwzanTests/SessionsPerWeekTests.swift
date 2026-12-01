// The trend's bars: how many sessions started in each of the last few weeks of the reader's calendar.

import Foundation
import SarfQuiz
import Testing
@testable import Awzan

@MainActor
@Suite("Sessions per week")
struct SessionsPerWeekTests {
    private let newYork = LocalClock.newYork

    /// One session of one answer starting at each of these times.
    ///
    /// Used by: the tests below.
    private func history(startedAt times: [Date]) throws -> HandBuiltHistory {
        let history = try HandBuiltHistory()
        for time in times {
            try history.saveSession(.custom, startedAt: time, answers: [.one(.produce, true, at: time)])
        }
        return history
    }

    /// A Gregorian calendar in `zone` whose weeks start on `firstWeekday`: 1 Sunday, 2 Monday.
    ///
    /// Used by: the tests below.
    private func calendar(_ zone: String, firstWeekday: Int) throws -> Calendar {
        var calendar = try LocalClock.calendar(zone)
        calendar.firstWeekday = firstWeekday
        return calendar
    }

    /// Read on Wednesday 4 Nov, weeks from Sunday: 18 Oct has none, 25 Oct two, 1 Nov one.
    @Test func eachWeekCountsItsSessionsAndAnEmptyWeekIsZero() throws {
        let history = try history(startedAt: [
            try LocalClock.time(newYork, 10, 26, 9, 0),
            try LocalClock.time(newYork, 10, 30, 9, 0),
            try LocalClock.time(newYork, 11, 2, 9, 0),
        ])
        let weeks = try history.stats(try calendar(newYork, firstWeekday: 1))
            .sessionsPerWeek(lastWeeks: 3, asOf: try LocalClock.time(newYork, 11, 4, 12, 0))
        #expect(weeks == [
            WeekSessionCount(weekStart: try LocalClock.time(newYork, 10, 18, 0, 0), sessionCount: 0),
            WeekSessionCount(weekStart: try LocalClock.time(newYork, 10, 25, 0, 0), sessionCount: 2),
            WeekSessionCount(weekStart: try LocalClock.time(newYork, 11, 1, 0, 0), sessionCount: 1),
        ])
    }

    /// The weeks are the calendar's: Sunday 1 Nov is this week's from Sunday, last
    /// week's from Monday.
    @Test func theWeekStartsOnTheCalendarsFirstWeekday() throws {
        let history = try history(startedAt: [try LocalClock.time(newYork, 11, 1, 9, 0)])
        let now = try LocalClock.time(newYork, 11, 4, 12, 0)
        let fromSunday = try history.stats(try calendar(newYork, firstWeekday: 1)).sessionsPerWeek(lastWeeks: 2, asOf: now)
        let fromMonday = try history.stats(try calendar(newYork, firstWeekday: 2)).sessionsPerWeek(lastWeeks: 2, asOf: now)
        #expect(fromSunday.map(\.sessionCount) == [0, 1])
        #expect(fromMonday.map(\.sessionCount) == [1, 0])
        #expect(fromMonday.map(\.weekStart) == [try LocalClock.time(newYork, 10, 26, 0, 0),
                                                 try LocalClock.time(newYork, 11, 2, 0, 0)])
    }

    /// 23:30 on Saturday 31 Oct in New York is 03:30 on Sunday 1 Nov in UTC: last
    /// week's in New York, this week's in UTC.
    @Test func aLateSessionKeepsTheReadersLocalWeek() throws {
        let history = try history(startedAt: [try LocalClock.time(newYork, 10, 31, 23, 30)])
        let now = try LocalClock.time(LocalClock.utc, 11, 4, 12, 0)
        let inNewYork = try history.stats(try calendar(newYork, firstWeekday: 1)).sessionsPerWeek(lastWeeks: 2, asOf: now)
        let inUTC = try history.stats(try calendar(LocalClock.utc, firstWeekday: 1)).sessionsPerWeek(lastWeeks: 2, asOf: now)
        #expect(inNewYork.map(\.sessionCount) == [1, 0])
        #expect(inUTC.map(\.sessionCount) == [0, 1])
    }

    /// A session before the first week, and one with no answers, are not counted.
    @Test func onlySavedSessionsInTheWeeksCount() throws {
        let history = try history(startedAt: [try LocalClock.time(newYork, 10, 24, 23, 59)])
        try history.saveSession(.custom, startedAt: try LocalClock.time(newYork, 11, 3, 9, 0), answers: [])
        let weeks = try history.stats(try calendar(newYork, firstWeekday: 1))
            .sessionsPerWeek(lastWeeks: 2, asOf: try LocalClock.time(newYork, 11, 4, 12, 0))
        #expect(weeks.map(\.sessionCount) == [0, 0])
    }
}
