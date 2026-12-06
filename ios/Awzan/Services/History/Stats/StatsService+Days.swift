// The day streak and this week: answers and questions counted by the local day of the reader's calendar.

import Foundation
import SwiftData

extension StatsService {
    /// Local days in a row with at least one answer, counting back from today's.
    /// A today with none yet doesn't break it: the count starts from yesterday.
    /// 0 when neither today nor yesterday has one. No upper limit.
    ///
    /// Used by: Home's stat strip, Results' streak line.
    func dayStreak(asOf now: Date) throws -> Int {
        Self.dayStreak(answeredDayStarts: try answeredDayStarts(), asOf: now, calendar: calendar)
    }

    /// Questions answered on today's local day or the six before it: seven whole
    /// days, however long a clock change makes one. A parse card is one.
    ///
    /// Used by: Home's stat strip.
    func questionsThisWeek(asOf now: Date) throws -> Int {
        // CHOICE: bounded at the end of today too, so a question dated later, under a
        // clock since set back, is not this week's.
        let weekStart = Self.startOfDay(-6, from: now, calendar: calendar)
        let tomorrowStart = Self.startOfDay(1, from: now, calendar: calendar)
        return try context.fetchCount(FetchDescriptor<SavedAnswer>(
            predicate: #Predicate { $0.answeredAt >= weekStart && $0.answeredAt < tomorrowStart }))
    }

    /// The day streak over days already found: counting back from today's.
    ///
    ///     answered 2, 3 and 4 Nov, read on 4 Nov   →   3
    ///
    /// Used by: dayStreak(asOf:); DayStreakTests.
    nonisolated static func dayStreak(answeredDayStarts: Set<Date>, asOf now: Date, calendar: Calendar) -> Int {
        var streak = 0
        for daysBack in 0... {
            if answeredDayStarts.contains(startOfDay(-daysBack, from: now, calendar: calendar)) {
                streak += 1
            } else if daysBack > 0 {
                break
            }
        }
        return streak
    }

    // CHOICE: a local day is keyed by the instant it starts, `calendar.startOfDay(for:)`,
    // not by its year, month and day.
    /// Every local day with at least one answer, as the instant it starts.
    ///
    /// Used by: answeredDayStarts().
    nonisolated static func answeredDayStarts(of answeredAt: [Date], calendar: Calendar) -> Set<Date> {
        // A parse card's rows share one time, so each time's day is worked out once.
        Set(Set(answeredAt).map { calendar.startOfDay(for: $0) })
    }

    // CHOICE: a step is a calendar day from the start of today, not 86 400 s, so a
    // day the clocks change is still one day.
    /// The start of the local day `offset` days from `now`'s: 0 today, -1 yesterday.
    ///
    /// Used by: dayStreak, questionsThisWeek.
    nonisolated static func startOfDay(_ offset: Int, from now: Date, calendar: Calendar) -> Date {
        guard let day = calendar.date(byAdding: .day, value: offset, to: calendar.startOfDay(for: now)) else {
            preconditionFailure("\(offset) days from \(now) is outside the calendar")
        }
        // Again, for a time zone whose clock change skips a midnight.
        return calendar.startOfDay(for: day)
    }

    // CHOICE: only the time is read off each row, so Home's streak reads no other column.
    /// Every local day with at least one stored answer.
    ///
    /// Used by: dayStreak(asOf:).
    private func answeredDayStarts() throws -> Set<Date> {
        Self.answeredDayStarts(of: try context.fetch(FetchDescriptor<SavedVerdict>()).map(\.answeredAt),
                               calendar: calendar)
    }
}
