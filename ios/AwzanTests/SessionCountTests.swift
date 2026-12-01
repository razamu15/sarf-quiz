// The overview's counts: sessions with an answer, and answers counted as verdict rows.

import Foundation
import SarfQuiz
import Testing
@testable import Awzan

@MainActor
@Suite("The session count")
struct SessionCountTests {
    private let answeredAt = HistoryContainer.answeredAt

    /// The stats over `history`, read in UTC.
    ///
    /// Used by: the tests below.
    private func stats(_ history: HandBuiltHistory) throws -> StatsService {
        history.stats(try LocalClock.calendar(LocalClock.utc))
    }

    @Test func noHistoryIsNoSessions() throws {
        let history = try HandBuiltHistory()
        #expect(try stats(history).sessionCount() == 0)
    }

    /// One parse card is one session and one question, over five answers in the accuracy.
    @Test func oneParseCardIsOneSessionAndOneQuestion() throws {
        let history = try HandBuiltHistory()
        try history.saveSession(.preset(.salim), startedAt: answeredAt,
                                answers: [.parseCard(at: answeredAt, wrong: [.doer])])
        #expect(try stats(history).sessionCount() == 1)
        #expect(try stats(history).storedQuestionCount() == 1)
        #expect(try stats(history).overallAccuracy()?.answered == 5)
    }

    @Test func everySavedSessionCounts() throws {
        let history = try HandBuiltHistory()
        try history.saveSession(.custom, startedAt: answeredAt, answers: [.one(.produce, true, at: answeredAt)])
        try history.saveSession(.endless, startedAt: answeredAt + 60, answers: [
            .one(.produce, false, at: answeredAt + 60), .one(.produce, true, at: answeredAt + 70),
        ])
        #expect(try stats(history).sessionCount() == 2)
    }

    /// A session with no answers, which the writer never saves, is not a quiz.
    @Test func aSessionWithNoAnswersIsNotCounted() throws {
        let history = try HandBuiltHistory()
        try history.saveSession(.custom, startedAt: answeredAt, answers: [])
        try history.saveSession(.custom, startedAt: answeredAt, answers: [.one(.produce, true, at: answeredAt)])
        #expect(try stats(history).sessionCount() == 1)
    }
}
