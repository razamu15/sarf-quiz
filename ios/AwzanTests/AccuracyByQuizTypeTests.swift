// Accuracy per quiz type: reading and writing a word side by side, never merged into one number.

import Foundation
import SarfQuiz
import SwiftData
import Testing
@testable import Awzan

@MainActor
@Suite("Accuracy per quiz type")
struct AccuracyByQuizTypeTests {
    private let answeredAt = HistoryContainer.answeredAt

    /// Accuracy per quiz type over `history`.
    ///
    /// Used by: the tests below.
    private func byQuizType(_ history: HandBuiltHistory) throws -> GroupedAccuracy<QuizTypeAccuracy> {
        try history.stats(try LocalClock.calendar(LocalClock.utc)).accuracyByQuizType()
    }

    @Test func noHistoryIsNoRows() throws {
        #expect(try byQuizType(try HandBuiltHistory()) == GroupedAccuracy(rows: [], answersWithUnknownValue: 0))
    }

    /// Each quiz type with answers has its own row, in QuizType's order, and there is no row for all of them.
    @Test func eachQuizTypeHasItsOwnRow() throws {
        let history = try HandBuiltHistory()
        let word = try SampleWords.wrote(.i)
        try history.saveRows(HandBuiltRow.tally(word, .produce, .produce, correct: 1, of: 4, at: answeredAt)
                             + HandBuiltRow.tally(word, .identify, .form, correct: 3, of: 3, at: answeredAt)
                             + HandBuiltRow.tally(try HistoryContainer.passiveParticipleX(), .derived, .derivedKind,
                                                  correct: 0, of: 1, at: answeredAt),
                             startedAt: answeredAt)
        #expect(try byQuizType(history) == GroupedAccuracy(rows: [
            QuizTypeAccuracy(quizType: .identify, accuracy: Accuracy(correct: 3, answered: 3)),
            QuizTypeAccuracy(quizType: .produce, accuracy: Accuracy(correct: 1, answered: 4)),
            QuizTypeAccuracy(quizType: .derived, accuracy: Accuracy(correct: 0, answered: 1)),
        ], answersWithUnknownValue: 0))
    }

    /// A row saved under a quiz type this version doesn't know is left out and counted.
    @Test func anUnknownQuizTypeIsLeftOutAndCounted() throws {
        let history = try HandBuiltHistory()
        try history.saveRows(HandBuiltRow.tally(try SampleWords.wrote(.i), .produce, .produce, correct: 1, of: 3,
                                                at: answeredAt),
                             startedAt: answeredAt)
        let row = try #require(try history.context.fetch(FetchDescriptor<SavedVerdict>()).first)
        row.quizType = "dictation"
        try history.context.save()
        let byQuizType = try byQuizType(history)
        #expect(byQuizType.answersWithUnknownValue == 1)
        #expect(byQuizType.rows.map(\.quizType) == [.produce])
        #expect(byQuizType.rows.map(\.accuracy.answered) == [2])
    }
}
