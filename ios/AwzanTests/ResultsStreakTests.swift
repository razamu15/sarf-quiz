// Results' day streak: read once from saved history when the model is made, and left out when the read fails.

import Foundation
import SarfQuiz
import Testing
@testable import Awzan

@MainActor
@Suite("Results' day streak")
struct ResultsStreakTests {
    private let newYork = LocalClock.newYork

    /// A finished run of one right parse card. Its own answers aren't saved:
    /// the streak reads only the history handed in.
    ///
    /// Used by: the tests below.
    private func finishedRun() throws -> QuizRun {
        try ResultsAnswers.finishedRun(of: [ResultsAnswers.parse(try ResultsAnswers.taNsuruCard())],
                                       quizType: .identify)
    }

    /// Answers saved on 3 and 4 Nov, read on 4 Nov in New York: two days.
    @Test func theStreakIsReadFromSavedHistory() throws {
        let history = try HandBuiltHistory()
        for answeredAt in [try LocalClock.time(newYork, 11, 3, 9, 0), try LocalClock.time(newYork, 11, 4, 8, 0)] {
            try history.saveSession(.custom, startedAt: answeredAt, answers: [.parseCard(at: answeredAt)])
        }
        let model = ResultsModel(finished: try finishedRun(), doerRowName: .pronoun, stats: history.stats(try LocalClock.calendar(newYork)),
                                 now: try LocalClock.time(newYork, 11, 4, 12, 0))
        #expect(model.dayStreak == 2)
    }

    /// No saved answer is a streak of 0, read and known, not a failed read.
    @Test func noHistoryIsAStreakOfZero() throws {
        let history = try HandBuiltHistory()
        let model = ResultsModel(finished: try finishedRun(), doerRowName: .pronoun, stats: history.stats(try LocalClock.calendar(newYork)),
                                 now: try LocalClock.time(newYork, 11, 4, 12, 0))
        #expect(model.dayStreak == 0)
    }

    /// A read that throws leaves the streak out, never a 0.
    @Test func aFailedReadLeavesTheStreakOut() throws {
        let model = ResultsModel(finished: try finishedRun(), doerRowName: .pronoun, readDayStreak: { throw StreakReadFailure() })
        #expect(model.dayStreak == nil)
    }

    /// Stands in for a history store that can't be read.
    private struct StreakReadFailure: Error {}
}
