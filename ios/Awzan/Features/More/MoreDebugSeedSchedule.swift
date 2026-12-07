// Which days the seeded sittings fall on, and when each day's first one begins. Only in a debug build.

#if DEBUG
import Foundation
import SarfQuiz

/// The days of one batch, oldest first, each with the sittings played on it.
///
///     34 days back   07:40   [a Home drill]
///      3 days back   16:05   [Break down the word, then its misses drilled again]
///      0 days back   now − 20 min   [a Home drill]
///
/// Used by: DebugHistorySeeder.
struct SeedSchedule {
    /// One day with sittings. `firstSittingBegins` is when the day's first one starts;
    /// the next begins some time after the one before it ends.
    struct Day {
        let daysBack: Int
        let firstSittingBegins: Date
        let sittings: [SeedSitting]
    }

    let days: [Day]

    /// How far back a batch reaches, in whole days before today.
    static let daysCovered = 35
    /// How many earlier days of the 35 get sittings. Today is on top of these when it has room.
    private static let activeDayCount = 24
    /// The most sittings one day holds.
    private static let sittingsPerDayLimit = 3
    /// How long before the moment of seeding today's sitting begins.
    private static let todaysLeadTime: TimeInterval = 20 * 60

    /// Spreads `SeedScript`'s sittings over the last 35 days: today when there is
    /// room for its short sitting, then yesterday and the two days before it
    /// always, then others picked at random, leaving gaps. The same random source
    /// gives the same schedule for the same `now`.
    ///
    ///     now 2026-11-30 14:00   →   a sitting at 13:40 today, one each on 29, 28 and 27 Nov, and 20 more days
    ///
    /// Throws if the calendar gives no start for a day.
    ///
    /// Used by: DebugHistorySeeder, at the start of a batch; MoreDebugSeedHistoryTests.
    static func make(now: Date, calendar: Calendar, using random: inout SeededRandomSource) throws -> SeedSchedule {
        let today = calendar.startOfDay(for: now)
        let todaysStart = now.addingTimeInterval(-todaysLeadTime)
        // Too soon after midnight for today to hold a sitting that ends before now.
        let todayHasRoom = todaysStart >= today

        // Yesterday and the two days before are always active, so a streak shows.
        let guaranteedDaysBack = [1, 2, 3]
        let chosenDaysBack = (4..<daysCovered).shuffled(using: &random)
        let activeDaysBack = guaranteedDaysBack + chosenDaysBack.prefix(activeDayCount - guaranteedDaysBack.count)
        let daysBackWithSittings = (todayHasRoom ? [0] : []) + activeDaysBack

        // Today's sitting is fixed; every other sitting goes on an earlier day, each day
        // taking one first and the rest handed round up to the day limit.
        var otherSittings = SeedScript.otherSittings.shuffled(using: &random)
        if !todayHasRoom { otherSittings.append(SeedScript.todaysSitting) }
        var sittingsByDay: [Int: [SeedSitting]] = [:]
        if todayHasRoom { sittingsByDay[0] = [SeedScript.todaysSitting] }
        for daysBack in activeDaysBack where !otherSittings.isEmpty {
            sittingsByDay[daysBack, default: []].append(otherSittings.removeFirst())
        }
        var roundRobin = activeDaysBack.shuffled(using: &random)
        while !otherSittings.isEmpty {
            guard let daysBack = roundRobin.first(where: { sittingsByDay[$0, default: []].count < sittingsPerDayLimit })
            else { preconditionFailure("the script has more sittings than the days can hold") }
            sittingsByDay[daysBack, default: []].append(otherSittings.removeFirst())
            roundRobin.append(roundRobin.removeFirst())
        }

        let days: [Day] = try daysBackWithSittings.sorted(by: >).map { daysBack in
            guard let dayStart = calendar.date(byAdding: .day, value: -daysBack, to: today) else {
                throw SeedError.calendarGaveNoDay(daysBack: daysBack)
            }
            // Today's sitting begins just before now. Other days start between 07:00 and 16:59.
            let firstSittingBegins = daysBack == 0
                ? todaysStart
                : dayStart.addingTimeInterval(TimeInterval(Int.random(in: 7..<17, using: &random) * 3600
                                                           + Int.random(in: 0..<60, using: &random) * 60))
            return Day(daysBack: daysBack, firstSittingBegins: firstSittingBegins,
                       sittings: sittingsByDay[daysBack, default: []])
        }
        return SeedSchedule(days: days)
    }
}

/// Why a batch could not be written.
///
/// Used by: SeedSchedule, DebugHistorySeeder.
enum SeedError: Error, Equatable, LocalizedError {
    case calendarGaveNoDay(daysBack: Int)
    /// A session of a set length was told to run until stopped, or an endless one to run to its end.
    case endingDoesNotMatchLength(sessionNumber: Int)

    var errorDescription: String? {
        switch self {
        case .calendarGaveNoDay(let daysBack): "The calendar has no day \(daysBack) days back."
        case .endingDoesNotMatchLength(let number): "Session \(number): its ending doesn't fit its length."
        }
    }
}
#endif
