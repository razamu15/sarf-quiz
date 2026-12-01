// The trend line: right out of answered on each of the last few local days, nil on a day with none.

import Foundation
import SarfQuiz
import Testing
@testable import Awzan

@MainActor
@Suite("Accuracy per day")
struct AccuracyPerDayTests {
    private let newYork = LocalClock.newYork

    /// The trend read in `zone` at `now`.
    ///
    /// Used by: the tests below.
    private func trend(_ history: HandBuiltHistory, days: Int, in zone: String,
                       asOf now: Date) throws -> [DayAccuracy] {
        try history.stats(try LocalClock.calendar(zone)).accuracyPerDay(lastDays: days, asOf: now)
    }

    /// The start of a day on a New York or UTC wall clock.
    ///
    /// Used by: the tests below.
    private func midnight(_ zone: String, _ month: Int, _ day: Int) throws -> Date {
        try LocalClock.time(zone, month, day, 0, 0)
    }

    /// No answers: one entry per day, oldest first, each with no accuracy.
    @Test func noHistoryIsADayWithNoAccuracyForEachDay() throws {
        let days = try trend(try HandBuiltHistory(), days: 3, in: newYork, asOf: try LocalClock.time(newYork, 11, 4, 12, 0))
        #expect(days == [
            DayAccuracy(dayStart: try midnight(newYork, 11, 2), accuracy: nil),
            DayAccuracy(dayStart: try midnight(newYork, 11, 3), accuracy: nil),
            DayAccuracy(dayStart: try midnight(newYork, 11, 4), accuracy: nil),
        ])
    }

    /// Answers on 2 and 4 Nov: 3 Nov, with none, is nil, never 0. A parse card is five rows.
    @Test func aDayWithNoAnswersIsNilNeverZero() throws {
        let history = try HandBuiltHistory()
        let second = try LocalClock.time(newYork, 11, 2, 9, 0)
        let fourth = try LocalClock.time(newYork, 11, 4, 9, 0)
        try history.saveSession(.custom, startedAt: second, answers: [.parseCard(at: second, wrong: [.doer])])
        try history.saveSession(.custom, startedAt: fourth, answers: [
            .one(.produce, false, at: fourth), .one(.produce, false, at: fourth + 60),
        ])
        let days = try trend(history, days: 3, in: newYork, asOf: try LocalClock.time(newYork, 11, 4, 12, 0))
        #expect(days.map(\.accuracy) == [Accuracy(correct: 4, answered: 5), nil, Accuracy(correct: 0, answered: 2)])
    }

    /// Only the days asked for: 28 Oct is before a seven-day window read on 4 Nov,
    /// and an answer dated 5 Nov is after it.
    @Test func answersOutsideTheDaysAreLeftOut() throws {
        let history = try HandBuiltHistory()
        let before = try LocalClock.time(newYork, 10, 28, 23, 59, 59)
        let first = try LocalClock.time(newYork, 10, 29, 0, 0, 0)
        let after = try LocalClock.time(newYork, 11, 5, 0, 0, 0)
        try history.saveSession(.custom, startedAt: before, answers: [
            .one(.form, true, at: before), .one(.form, true, at: first), .one(.form, true, at: after),
        ])
        let days = try trend(history, days: 7, in: newYork, asOf: try LocalClock.time(newYork, 11, 4, 12, 0))
        #expect(days.count == 7)
        #expect(days.first == DayAccuracy(dayStart: first, accuracy: Accuracy(correct: 1, answered: 1)))
        #expect(days.dropFirst().allSatisfy { $0.accuracy == nil })
    }

    /// 23:30 on 3 Nov in New York is 04:30 on 4 Nov in UTC: it is 3 Nov's read in
    /// New York, and 4 Nov's read in UTC.
    @Test func anEveningAnswerKeepsTheReadersLocalDay() throws {
        let history = try HandBuiltHistory()
        let evening = try LocalClock.time(newYork, 11, 3, 23, 30)
        try history.saveSession(.custom, startedAt: evening, answers: [.one(.voice, true, at: evening)])
        let now = try LocalClock.time(LocalClock.utc, 11, 4, 18, 0)

        let inNewYork = try trend(history, days: 2, in: newYork, asOf: now)
        #expect(inNewYork == [
            DayAccuracy(dayStart: try midnight(newYork, 11, 3), accuracy: Accuracy(correct: 1, answered: 1)),
            DayAccuracy(dayStart: try midnight(newYork, 11, 4), accuracy: nil),
        ])
        let inUTC = try trend(history, days: 2, in: LocalClock.utc, asOf: now)
        #expect(inUTC == [
            DayAccuracy(dayStart: try midnight(LocalClock.utc, 11, 3), accuracy: nil),
            DayAccuracy(dayStart: try midnight(LocalClock.utc, 11, 4), accuracy: Accuracy(correct: 1, answered: 1)),
        ])
    }

    /// 1 Nov 2026 in New York is 25 hours long: its last hour is still 1 Nov.
    @Test func aDayTheClocksGoBackIsOneEntry() throws {
        let history = try HandBuiltHistory()
        let late = try LocalClock.time(newYork, 11, 1, 23, 30)
        try history.saveSession(.custom, startedAt: late, answers: [.one(.tense, false, at: late)])
        let days = try trend(history, days: 2, in: newYork, asOf: try LocalClock.time(newYork, 11, 2, 9, 0))
        #expect(days == [
            DayAccuracy(dayStart: try midnight(newYork, 11, 1), accuracy: Accuracy(correct: 0, answered: 1)),
            DayAccuracy(dayStart: try midnight(newYork, 11, 2), accuracy: nil),
        ])
    }
}
