// A saved answer read back: the Answer it was written from, or, when this version can't decode it, its time, while its rows still count.

import Foundation
import SarfQuiz
import SwiftData
import Testing
@testable import Awzan

@MainActor
@Suite("Reading a saved answer back")
struct SavedAnswerReadTests {
    /// An answer the writer saved reads back as the same answer, every row's picks in order.
    @Test func aSavedAnswerReadsBackAsItWasGiven() throws {
        let container = try HistoryContainer.inMemory()
        let history = HistoryService(context: container.mainContext)
        let answer = try SampleAnswers.parseAnswer(wrong: [.doer, .mood], at: HistoryContainer.answeredAt)
        let session = try history.openSession(.custom, plan: HistoryContainer.practicePlan(),
                                              startedAt: HistoryContainer.answeredAt)
        try history.record(answer, in: session)

        let saved = try #require(try ModelContext(container).fetch(FetchDescriptor<SavedAnswer>()).first)
        guard case .readable(let read) = saved.read() else {
            Issue.record("a saved answer read back as unreadable")
            return
        }
        #expect(read == answer)
    }

    /// Bytes this version can't decode read as unreadable, with the answer's time.
    @Test func bytesThisVersionCantDecodeAreUnreadable() {
        let saved = SavedAnswer(answer: HandBuiltHistory.answerBytes, answeredAt: HistoryContainer.answeredAt)
        guard case .unreadable(let answeredAt) = saved.read() else {
            Issue.record("bytes that are no answer read back as readable")
            return
        }
        #expect(answeredAt == HistoryContainer.answeredAt)
    }

    /// An answer whose verb type is no longer known is unreadable too, not read as another type.
    @Test func anAnswerNamingAVerbTypeNoLongerKnownIsUnreadable() throws {
        let bytes = try JSONEncoder().encode(try SampleAnswers.parseAnswer(at: HistoryContainer.answeredAt))
        let renamed = try #require(String(data: bytes, encoding: .utf8)).replacingOccurrences(
            of: #""verbType":"salim""#, with: #""verbType":"salim_old""#)
        #expect(renamed != String(data: bytes, encoding: .utf8))
        let saved = SavedAnswer(answer: Data(renamed.utf8), answeredAt: HistoryContainer.answeredAt)
        guard case .unreadable = saved.read() else {
            Issue.record("an unknown verb type was read back")
            return
        }
    }

    /// An answer saved when feedback was one sentence has no word, citation or facts, so it is
    /// unreadable, not a crash and not an answer with the pieces made up.
    @Test func anAnswerSavedWithOneSentenceOfFeedbackIsUnreadable() throws {
        let bytes = try JSONEncoder().encode(try SampleAnswers.parseAnswer(at: HistoryContainer.answeredAt))
        var json = try #require(try JSONSerialization.jsonObject(with: bytes) as? [String: Any])
        var question = try #require(json["question"] as? [String: Any])
        question["feedback"] = ["explanation": "تَنْصُرُ — Form I, from نَصَرَ يَنْصُرُ.", "readings": ["she helps"]]
        json["question"] = question
        let saved = SavedAnswer(answer: try JSONSerialization.data(withJSONObject: json),
                                answeredAt: HistoryContainer.answeredAt)
        guard case .unreadable(let answeredAt) = saved.read() else {
            Issue.record("a one-sentence feedback was read back")
            return
        }
        #expect(answeredAt == HistoryContainer.answeredAt)
    }

    /// An answer that can't be read still counts in every number, through its rows.
    @Test func anUnreadableAnswerStillCounts() throws {
        let history = try HandBuiltHistory()
        let session = try history.saveSession(.custom, startedAt: HistoryContainer.answeredAt, answers: [
            .parseCard(at: HistoryContainer.answeredAt, wrong: [.doer]),
        ])
        guard case .unreadable = try #require(session.savedAnswers.first).read() else {
            Issue.record("the stand-in bytes read back as an answer")
            return
        }
        let stats = history.stats(try LocalClock.calendar(LocalClock.utc))
        #expect(try stats.storedQuestionCount() == 1)
        #expect(try stats.overallAccuracy() == Accuracy(correct: 4, answered: 5))
    }
}
