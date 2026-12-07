// The pronoun chart's counts: every row that asks who the doer is, under the pronoun the word really had.

import Foundation
import SarfCore
import SarfQuiz
import Testing
@testable import Awzan

@MainActor
@Suite("Doer accuracy by pronoun")
struct DoerAccuracyBySlotTests {
    private let answeredAt = HistoryContainer.answeredAt

    /// The rows of one Practice session of these answers, as the stats segment reads them.
    ///
    /// Used by: the tests below.
    private func rows(of answers: [Answer]) async throws -> [VerdictRow] {
        let history = try RecordedHistory()
        _ = try history.play(.custom, plan: HistoryContainer.practicePlan(), startedAt: answeredAt, answers: answers,
                             endedAt: answeredAt + 600)
        return try await StatsSnapshot.read(from: history.container, calendar: try LocalClock.calendar(LocalClock.utc),
                                            readAt: answeredAt + 600).verdictRows
    }

    /// The doer of تَنْصُرُ asked as gender, person and number, the gender wrong: هِيَ is 2 of 3.
    @Test func splitDoerRowsCountUnderTheWordsPronoun() async throws {
        let rows = try await rows(of: [try SampleAnswers.splitDoerParseAnswer(wrong: [.gender], at: answeredAt)])
        let chart = DoerAccuracyBySlot(of: rows, answeredSince: nil)
        #expect(chart.cells == [.p3fs: Accuracy(correct: 2, answered: 3)])
        #expect(chart.answersWithUnknownValue == 0)
    }

    /// One doer row, wrong; the card's other rows are no part of the chart.
    @Test func onlyTheDoerRowsCount() async throws {
        let rows = try await rows(of: [try SampleAnswers.parseAnswer(wrong: [.doer, .tense], at: answeredAt)])
        #expect(DoerAccuracyBySlot(of: rows, answeredSince: nil).cells == [.p3fs: Accuracy(correct: 0, answered: 1)])
    }

    /// A row answered before the reset is left out.
    @Test func rowsBeforeTheResetAreLeftOut() async throws {
        let rows = try await rows(of: [try SampleAnswers.parseAnswer(wrong: [.doer], at: answeredAt)])
        #expect(DoerAccuracyBySlot(of: rows, answeredSince: answeredAt + 1).cells.isEmpty)
    }
}
