// All-time accuracy: right rows out of all rows, and none at all before the first answer.

import Foundation
import SarfQuiz
import Testing
@testable import Awzan

@MainActor
@Suite("Overall accuracy")
struct OverallAccuracyTests {
    private let answeredAt = HistoryContainer.answeredAt

    /// Before any answer there is no accuracy, never 0%: Home says "No drills yet".
    @Test func noAnswersIsNoAccuracy() throws {
        let history = try HandBuiltHistory()
        #expect(try history.stats(try LocalClock.calendar(LocalClock.utc)).overallAccuracy() == nil)
    }

    /// One parse card with the doer row wrong is 4 of 5: rows, not cards.
    @Test func oneParseCardIsFourOfFive() throws {
        let history = try HandBuiltHistory()
        try history.saveSession(.preset(.salim), startedAt: answeredAt,
                                answers: [.parseCard(at: answeredAt, wrong: [.doer])])
        let stats = history.stats(try LocalClock.calendar(LocalClock.utc))
        #expect(try stats.overallAccuracy() == Accuracy(correct: 4, answered: 5))
    }

    /// Every answer wrong is 0 of 3, an accuracy, not an absent one.
    @Test func everyAnswerWrongIsZeroOfThem() throws {
        let history = try HandBuiltHistory()
        try history.saveTally(.produce, correct: 0, wrong: 3, at: answeredAt)
        let stats = history.stats(try LocalClock.calendar(LocalClock.utc))
        #expect(try stats.overallAccuracy() == Accuracy(correct: 0, answered: 3))
    }

    /// Every category and session counts, read and written alike.
    @Test func everyRowCounts() throws {
        let history = try HandBuiltHistory()
        try history.saveSession(.preset(.salim), startedAt: answeredAt,
                                answers: [.parseCard(at: answeredAt, wrong: [.mood, .doer])])
        try history.saveTally(.produce, correct: 2, wrong: 1, at: answeredAt + 3600)
        try history.saveTally(.derivedKind, correct: 1, wrong: 0, at: answeredAt + 7200)
        let stats = history.stats(try LocalClock.calendar(LocalClock.utc))
        #expect(try stats.overallAccuracy() == Accuracy(correct: 6, answered: 9))
    }
}
