// The history list: saved sessions newest first, a page at a time, each scored in questions, not verdict rows.

import Foundation
import SarfCore
import SarfQuiz
import SwiftData
import Testing
@testable import Awzan

@MainActor
@Suite("Session summaries")
struct SessionSummariesTests {
    private let answeredAt = HistoryContainer.answeredAt

    @Test func noHistoryIsNoSessions() throws {
        let history = try RecordedHistory()
        #expect(try history.browser.sessionSummaries(offset: 0, limit: 20).isEmpty)
    }

    /// A Sound verbs drill, closed: its kind, times, quiz type and score.
    @Test func aSessionAsTheListShowsIt() throws {
        let history = try RecordedHistory()
        let session = try history.play(.preset(.salim), plan: HistoryContainer.soundVerbsPlan(), startedAt: answeredAt - 60,
                                       answers: [try SampleAnswers.parseAnswer(wrong: [], at: answeredAt)],
                                       endedAt: answeredAt + 60)
        #expect(try history.browser.sessionSummaries(offset: 0, limit: 20) == [
            SessionSummary(sessionID: session.persistentModelID, sessionKind: .known(.preset(.salim)),
                           startedAt: answeredAt - 60, endedAt: answeredAt + 60, quizType: .success(.identify),
                           score: QuizScore(correct: 1, answered: 1)),
        ])
    }

    /// Two units: a parse card is one question in a session's score and in every count,
    /// and five or seven answers in the accuracy. It is right only when every row is.
    @Test func theScoreCountsQuestionsNotRows() throws {
        let history = try RecordedHistory()
        try history.play(.custom, plan: HistoryContainer.practicePlan(), startedAt: answeredAt, answers: [
            try SampleAnswers.parseAnswer(wrong: [.doer], at: answeredAt),
            try SampleAnswers.parseAnswer(wrong: [], at: answeredAt + 30),
            try SampleAnswers.splitDoerParseAnswer(wrong: [.number], at: answeredAt + 60),
            try SampleAnswers.splitDoerParseAnswer(wrong: [], at: answeredAt + 90),
        ], endedAt: answeredAt + 120)
        let summary = try #require(try history.browser.sessionSummaries(offset: 0, limit: 20).first)
        #expect(summary.score == QuizScore(correct: 2, answered: 4))
        #expect(try history.stats.storedQuestionCount() == 4)
        #expect(try history.stats.overallAccuracy() == Accuracy(correct: 22, answered: 24))
    }

    /// An answer this version can't read still counts in its session's score, through its rows.
    @Test func anUnreadableAnswerStillCountsInTheScore() throws {
        let history = try RecordedHistory()
        let session = try history.play(.custom, plan: HistoryContainer.practicePlan(), startedAt: answeredAt,
                                       answers: [try SampleAnswers.parseAnswer(wrong: [.doer], at: answeredAt)],
                                       endedAt: nil)
        try history.addUnreadableAnswer(to: session, verdicts: [(.form, true), (.doer, true)], at: answeredAt + 30)
        try history.addUnreadableAnswer(to: session, verdicts: [(.form, true), (.doer, false)], at: answeredAt + 60)
        let summary = try #require(try history.browser.sessionSummaries(offset: 0, limit: 20).first)
        #expect(summary.score == QuizScore(correct: 1, answered: 3))
        #expect(summary.endedAt == nil)
    }

    /// Five sessions, newest first, two to a page; past the last page is empty.
    @Test func pagesNewestFirst() throws {
        let history = try RecordedHistory()
        let starts = (0..<5).map { answeredAt + Double($0) * 3_600 }
        for start in starts.shuffled() {
            try history.play(.custom, plan: HistoryContainer.practicePlan(), startedAt: start,
                             answers: [try SampleAnswers.parseAnswer(wrong: [], at: start + 10)], endedAt: start + 20)
        }
        let browser = history.browser
        #expect(try browser.sessionSummaries(offset: 0, limit: 2).map(\.startedAt) == [starts[4], starts[3]])
        #expect(try browser.sessionSummaries(offset: 2, limit: 2).map(\.startedAt) == [starts[2], starts[1]])
        #expect(try browser.sessionSummaries(offset: 4, limit: 2).map(\.startedAt) == [starts[0]])
        #expect(try browser.sessionSummaries(offset: 5, limit: 2).isEmpty)
        #expect(try history.stats.sessionCount() == 5)
    }

    /// A session with no answers, which the writer never saves, is never listed.
    @Test func aSessionWithNoAnswersIsNotListed() throws {
        let history = try RecordedHistory()
        history.context.insert(SavedSession(sessionKind: .custom, plan: try JSONEncoder().encode(HistoryContainer.practicePlan()),
                                            startedAt: answeredAt + 600))
        try history.context.save()
        try history.play(.endless, plan: HistoryContainer.practicePlan(), startedAt: answeredAt,
                         answers: [try SampleAnswers.parseAnswer(wrong: [], at: answeredAt)], endedAt: nil)
        #expect(try history.browser.sessionSummaries(offset: 0, limit: 20).map(\.sessionKind) == [.known(.endless)])
    }

    /// A kind this version doesn't know is kept as saved, never guessed.
    @Test func anUnknownKindIsKeptAsSaved() throws {
        let history = try RecordedHistory()
        let session = try history.play(.replay, plan: HistoryContainer.practicePlan(), startedAt: answeredAt,
                                       answers: [try SampleAnswers.parseAnswer(wrong: [], at: answeredAt)], endedAt: nil)
        session.sessionKind = "classic"
        try history.context.save()
        #expect(try history.browser.sessionSummaries(offset: 0, limit: 20).map(\.sessionKind)
                == [.unknown(rawValue: "classic")])
    }

    /// The quiz type is the saved plan's; a plan that can't be read says why.
    @Test func theQuizTypeIsTheSavedPlans() throws {
        let history = try RecordedHistory()
        let writing = QuizPlan(quizType: .produce, tenses: [.mudari], voices: [.malum], moods: [.nasb], forms: [.i],
                               verbTypes: [.salim], derivedNounTypes: Set(DerivedNounType.allCases), length: .fixed(5))
        let unreadable = try history.play(.custom, plan: writing, startedAt: answeredAt,
                                          answers: [try SampleAnswers.produceAnswer(isCorrect: true, at: answeredAt)],
                                          endedAt: nil)
        let unknownType = try history.play(.custom, plan: writing, startedAt: answeredAt + 60,
                                           answers: [try SampleAnswers.produceAnswer(isCorrect: true, at: answeredAt + 60)],
                                           endedAt: nil)
        try history.play(.custom, plan: writing, startedAt: answeredAt + 120,
                         answers: [try SampleAnswers.produceAnswer(isCorrect: false, at: answeredAt + 120)], endedAt: nil)
        unreadable.plan = Data("not a plan".utf8)
        let planText = try #require(String(data: unknownType.plan, encoding: .utf8))
        unknownType.plan = Data(planText.replacingOccurrences(of: #""quizType":"produce""#,
                                                              with: #""quizType":"dictation""#).utf8)
        try history.context.save()
        #expect(try history.browser.sessionSummaries(offset: 0, limit: 20).map(\.quizType) == [
            .success(.produce), .failure(.unknownQuizType("dictation")), .failure(.unreadable),
        ])
    }
}
