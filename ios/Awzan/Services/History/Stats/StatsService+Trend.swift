// The trend: accuracy on each of the last few local days, and sessions in each of the last few weeks.

import Foundation
import SwiftData

extension StatsService {
    /// One entry per local day, oldest first and today last: right rows out of the
    /// rows answered that day. A day with none has a nil accuracy, never 0.
    ///
    ///     lastDays 3, read on 4 Nov   →   2 Nov 4 of 5 · 3 Nov nil · 4 Nov 9 of 10
    ///
    /// Used by: the stats tests, which check the stats segment's trend against it.
    func accuracyPerDay(lastDays dayCount: Int, asOf now: Date) throws -> [DayAccuracy] {
        let firstDayStart = Self.startOfDay(-(dayCount - 1), from: now, calendar: calendar)
        let tomorrowStart = Self.startOfDay(1, from: now, calendar: calendar)
        let rows = try context.fetch(FetchDescriptor<SavedVerdict>(
            predicate: #Predicate { $0.answeredAt >= firstDayStart && $0.answeredAt < tomorrowStart }))
        return Self.accuracyPerDay(of: rows.map(VerdictRow.init), lastDays: dayCount, asOf: now, calendar: calendar)
    }

    /// One entry per week of the calendar, oldest first and this week last: how
    /// many sessions started in it. A week starts on the calendar's first weekday.
    ///
    ///     lastWeeks 2, read on Wed 4 Nov, weeks from Sunday   →   from 25 Oct 3 · from 1 Nov 1
    ///
    /// Used by: the stats tests, which check the stats segment's week bars against it.
    func sessionsPerWeek(lastWeeks weekCount: Int, asOf now: Date) throws -> [WeekSessionCount] {
        let firstWeekStart = Self.startOfWeek(-(weekCount - 1), from: now, calendar: calendar)
        let nextWeekStart = Self.startOfWeek(1, from: now, calendar: calendar)
        let sessions = try context.fetch(FetchDescriptor<SavedSession>(
            predicate: #Predicate {
                $0.startedAt >= firstWeekStart && $0.startedAt < nextWeekStart && !$0.savedAnswers.isEmpty
            }))
        return Self.sessionsPerWeek(startedAt: sessions.map(\.startedAt), lastWeeks: weekCount, asOf: now,
                                    calendar: calendar)
    }

    /// The accuracy per day over rows already read. Rows outside the days are left out.
    ///
    /// Used by: accuracyPerDay(lastDays:asOf:); the stats segment's trend line, over a snapshot's rows.
    nonisolated static func accuracyPerDay(of rows: [VerdictRow], lastDays dayCount: Int, asOf now: Date,
                                           calendar: Calendar) -> [DayAccuracy] {
        precondition(dayCount >= 1, "a trend of \(dayCount) days")
        let firstDayStart = startOfDay(-(dayCount - 1), from: now, calendar: calendar)
        let tomorrowStart = startOfDay(1, from: now, calendar: calendar)
        var tallies: [Date: (correct: Int, answered: Int)] = [:]
        for row in rows where row.answeredAt >= firstDayStart && row.answeredAt < tomorrowStart {
            let dayStart = calendar.startOfDay(for: row.answeredAt)
            tallies[dayStart, default: (correct: 0, answered: 0)].answered += 1
            if row.isCorrect {
                tallies[dayStart, default: (correct: 0, answered: 0)].correct += 1
            }
        }
        return (0..<dayCount).map { index in
            let dayStart = startOfDay(index - (dayCount - 1), from: now, calendar: calendar)
            // No tally is a day with no answers: no accuracy.
            let accuracy = tallies[dayStart].map { Accuracy(correct: $0.correct, answered: $0.answered) }
            return DayAccuracy(dayStart: dayStart, accuracy: accuracy)
        }
    }

    /// The sessions per week over start times already read, each a session with an
    /// answer. A start outside the weeks is left out.
    ///
    /// Used by: sessionsPerWeek(lastWeeks:asOf:); the stats segment's week bars, over a snapshot's sessions.
    nonisolated static func sessionsPerWeek(startedAt sessionStarts: [Date], lastWeeks weekCount: Int, asOf now: Date,
                                            calendar: Calendar) -> [WeekSessionCount] {
        precondition(weekCount >= 1, "a trend of \(weekCount) weeks")
        let weekStarts = (0..<weekCount).map { startOfWeek($0 - (weekCount - 1), from: now, calendar: calendar) }
        let firstWeekStart = weekStarts[0]
        let nextWeekStart = startOfWeek(1, from: now, calendar: calendar)
        var counts: [Date: Int] = [:]
        for startedAt in sessionStarts where startedAt >= firstWeekStart && startedAt < nextWeekStart {
            counts[startOfWeek(0, from: startedAt, calendar: calendar), default: 0] += 1
        }
        return weekStarts.map { WeekSessionCount(weekStart: $0, sessionCount: counts[$0, default: 0]) }
    }

    /// The start of the week `offset` weeks from the one `now` is in: 0 this week,
    /// -1 last week.
    ///
    /// Used by: sessionsPerWeek, both.
    private nonisolated static func startOfWeek(_ offset: Int, from now: Date, calendar: Calendar) -> Date {
        guard let thisWeek = calendar.dateInterval(of: .weekOfYear, for: now),
              let dayInWeek = calendar.date(byAdding: .weekOfYear, value: offset, to: thisWeek.start),
              let week = calendar.dateInterval(of: .weekOfYear, for: dayInWeek) else {
            preconditionFailure("\(offset) weeks from \(now) is outside the calendar")
        }
        return week.start
    }
}
