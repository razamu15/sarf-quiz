// Every number Home, Results and More show from saved history, counted from the saved rows each time it is asked.

import Foundation
import SarfQuiz
import SwiftData

/// Every number Home, Results and More show from history, counted from the
/// saved rows each time it is asked. Nothing is kept ahead, so deleting history
/// changes every number at once.
///
///     dayStreak         3            answers on 2, 3 and 4 Nov, read on 4 Nov
///     answersThisWeek   86           a parse card is five
///     overallAccuracy   61 of 86
///     weakestCategory   mood, 23 of 40
///
/// A day is a local day of `calendar`, worked out when a number is read: 23:30 on
/// 3 Nov in New York counts for 3 Nov there, and for 4 Nov once read in London.
///
/// Used by: AppModel (makes the one, beside the history service, and hands its
/// count to More's history model), HomeStatsReads (Home's five reads, which
/// HomeModel makes), ResultsModel (the streak line), the stats tests,
/// AppModelOpenQuizTests.
@MainActor struct StatsService {
    private let context: ModelContext
    private let calendar: Calendar

    // CHOICE: the calendar is given, never read here: the app passes
    // `Calendar.autoupdatingCurrent`, and the tests a fixed time zone.
    init(context: ModelContext, calendar: Calendar) {
        self.context = context
        self.calendar = calendar
    }

    /// Local days in a row with at least one answer, counting back from today's.
    /// A today with none yet doesn't break it: the count starts from yesterday.
    /// 0 when neither today nor yesterday has one. No upper limit.
    ///
    /// Used by: Home's stat strip, Results' streak line.
    func dayStreak(asOf now: Date) throws -> Int {
        // CHOICE: a local day is keyed by the instant it starts, `calendar.startOfDay(for:)`,
        // not by its year, month and day.
        let answeredDays = Set(try context.fetch(FetchDescriptor<SavedVerdict>()).map {
            calendar.startOfDay(for: $0.answeredAt)
        })
        var streak = 0
        for daysBack in 0... {
            if answeredDays.contains(startOfDay(-daysBack, from: now)) {
                streak += 1
            } else if daysBack > 0 {
                break
            }
        }
        return streak
    }

    /// Rows answered on today's local day or the six before it: seven whole days,
    /// however long a clock change makes one. A parse card is five.
    ///
    /// Used by: Home's stat strip.
    func answersThisWeek(asOf now: Date) throws -> Int {
        // CHOICE: bounded at the end of today too, so an answer dated later, under a
        // clock since set back, is not this week's.
        let weekStart = startOfDay(-6, from: now)
        let tomorrowStart = startOfDay(1, from: now)
        return try context.fetchCount(FetchDescriptor<SavedVerdict>(
            predicate: #Predicate { $0.answeredAt >= weekStart && $0.answeredAt < tomorrowStart }))
    }

    // ACCEPTED TRADE-OFF: one figure over every quiz type, so recognising a word and
    // writing one are mixed; telling them apart is the detailed stats screen's.
    /// Right rows out of all rows. Nil with none, never 0: Home then says "No
    /// drills yet".
    ///
    /// Used by: Home's stat strip.
    func overallAccuracy() throws -> Accuracy? {
        let answered = try context.fetchCount(FetchDescriptor<SavedVerdict>())
        guard answered > 0 else { return nil }
        let correct = try context.fetchCount(FetchDescriptor<SavedVerdict>(predicate: #Predicate { $0.isCorrect }))
        return Accuracy(correct: correct, answered: answered)
    }

    /// Of the categories with at least `minimumAnswers` rows, the one with the
    /// lowest accuracy, compared exactly: mood at 143 of 250 is weaker than doer at
    /// 287 of 500. A tie goes to the larger sample, then to the category first in
    /// `JudgementCategory`'s order. Nil when none has enough: Home draws no row.
    ///
    /// Used by: Home's weakest question row, which passes 20.
    func weakestCategory(minimumAnswers: Int) throws -> CategoryAccuracy? {
        var tallies: [String: (answered: Int, correct: Int)] = [:]
        for row in try context.fetch(FetchDescriptor<SavedVerdict>()) {
            tallies[row.judgementCategory, default: (answered: 0, correct: 0)].answered += 1
            if row.isCorrect {
                tallies[row.judgementCategory, default: (answered: 0, correct: 0)].correct += 1
            }
        }
        let qualifying = tallies.compactMap { id, tally -> CategoryAccuracy? in
            // An id this version doesn't know has no label to show, so it is left out.
            guard tally.answered >= minimumAnswers, let category = JudgementCategory(rawValue: id) else { return nil }
            return CategoryAccuracy(judgementCategory: category,
                                    accuracy: Accuracy(correct: tally.correct, answered: tally.answered))
        }
        return qualifying.min(by: Self.isWeaker)
    }

    /// The drill of the latest session, by `startedAt`, that a Home drill started.
    /// Nil before the first: Home shows Sound verbs, "Start here". A kind this
    /// version can't read is not a drill.
    ///
    /// Used by: Home's hero.
    func lastDrillPreset() throws -> DrillPreset? {
        let drillIDs = DrillPreset.allCases.map(\.rawValue)
        var latest = FetchDescriptor<SavedSession>(
            predicate: #Predicate { drillIDs.contains($0.sessionKind) },
            sortBy: [SortDescriptor(\.startedAt, order: .reverse)])
        latest.fetchLimit = 1
        guard let session = try context.fetch(latest).first else { return nil }
        // CHOICE: read back through `SessionKind`, the one reader of a stored kind; an id
        // fetched as a drill's that isn't one stops the app.
        guard case .preset(let drill) = SessionKind(rawValue: session.sessionKind) else {
            preconditionFailure("\(session.sessionKind) was fetched as a drill's id")
        }
        return drill
    }

    /// How many rows are stored: one per verdict, so a parse card is five. 0 when
    /// none: More says "Nothing stored yet".
    ///
    /// Used by: More's Delete my history, its subtitle and its confirmation.
    func storedAnswerCount() throws -> Int {
        try context.fetchCount(FetchDescriptor<SavedVerdict>())
    }

    // CHOICE: a step is a calendar day from the start of today, not 86 400 s, so a
    // day the clocks change is still one day.
    /// The start of the local day `offset` days from `now`'s: 0 today, -1 yesterday.
    ///
    /// Used by: dayStreak, answersThisWeek.
    private func startOfDay(_ offset: Int, from now: Date) -> Date {
        guard let day = calendar.date(byAdding: .day, value: offset, to: calendar.startOfDay(for: now)) else {
            preconditionFailure("\(offset) days from \(now) is outside the calendar")
        }
        // Again, for a time zone whose clock change skips a midnight.
        return calendar.startOfDay(for: day)
    }

    /// Whether `one` is weaker than `other`: the lower accuracy, compared by cross
    /// multiplying; at a tie the larger sample; then the category first in case order.
    ///
    /// Used by: weakestCategory.
    private static func isWeaker(_ one: CategoryAccuracy, _ other: CategoryAccuracy) -> Bool {
        let oneRight = one.accuracy.correct * other.accuracy.answered
        let otherRight = other.accuracy.correct * one.accuracy.answered
        if oneRight != otherRight {
            return oneRight < otherRight
        }
        if one.accuracy.answered != other.accuracy.answered {
            return one.accuracy.answered > other.accuracy.answered
        }
        let caseOrder = JudgementCategory.allCases
        return caseOrder.firstIndex(of: one.judgementCategory)! < caseOrder.firstIndex(of: other.judgementCategory)!
    }
}
