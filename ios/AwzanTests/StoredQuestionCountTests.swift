// The count Delete my history shows: every stored question, so a parse card is one.

import Foundation
import SarfQuiz
import Testing
@testable import Awzan

@MainActor
@Suite("The stored question count")
struct StoredQuestionCountTests {
    private let answeredAt = HistoryContainer.answeredAt

    /// Nothing stored: More says "Nothing stored yet".
    @Test func nothingStoredIsZero() throws {
        let history = try HandBuiltHistory()
        #expect(try history.stats(try LocalClock.calendar(LocalClock.utc)).storedQuestionCount() == 0)
    }

    /// Two parse cards and a written word are three questions, over two sessions.
    @Test func everyQuestionIsCounted() throws {
        let history = try HandBuiltHistory()
        try history.saveSession(.preset(.salim), startedAt: answeredAt, answers: [
            .parseCard(at: answeredAt, wrong: [.doer]), .parseCard(at: answeredAt + 30),
        ])
        try history.saveSession(.custom, startedAt: answeredAt + 3600,
                                answers: [.one(.produce, false, at: answeredAt + 3600)])
        let stats = history.stats(try LocalClock.calendar(LocalClock.utc))
        #expect(try stats.storedQuestionCount() == 3)
    }

    /// Questions from every day ever count, not only this week's.
    @Test func oldQuestionsCountToo() throws {
        let history = try HandBuiltHistory()
        let longAgo = try LocalClock.time(LocalClock.utc, 1, 2, 9, 0)
        try history.saveTally(.mood, correct: 3, wrong: 4, at: longAgo)
        let stats = history.stats(try LocalClock.calendar(LocalClock.utc))
        #expect(try stats.storedQuestionCount() == 7)
        #expect(try stats.questionsThisWeek(asOf: try LocalClock.time(LocalClock.utc, 11, 4, 12, 0)) == 0)
    }
}
