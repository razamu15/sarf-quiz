// One saved session in full: every answer read back in the order given, and its plan read back for Same setup again.

import Foundation
import SarfCore
import SarfQuiz
import SwiftData
import Testing
@testable import Awzan

@MainActor
@Suite("Session detail")
struct SessionDetailTests {
    private let answeredAt = HistoryContainer.answeredAt
    private let everyType = VerbType.allCases

    /// The answers in order, each read back as given; an answer this version can't
    /// read keeps its place, by when it was given.
    @Test func everyAnswerInTheOrderGiven() throws {
        let history = try RecordedHistory()
        let first = try SampleAnswers.parseAnswer(wrong: [.doer], at: answeredAt)
        let third = try SampleAnswers.splitDoerParseAnswer(wrong: [], at: answeredAt + 60)
        let session = try history.play(.preset(.salim), plan: HistoryContainer.soundVerbsPlan(), startedAt: answeredAt,
                                       answers: [first, third], endedAt: answeredAt + 90)
        try history.addUnreadableAnswer(to: session, verdicts: [(.form, true)], at: answeredAt + 30)

        let detail = try #require(try history.browser.sessionDetail(session.persistentModelID, playableTypes: everyType))
        #expect(detail.answers.count == 3)
        guard detail.answers.count == 3,
              case .readable(let readFirst) = detail.answers[0],
              case .unreadable(let unreadableAt) = detail.answers[1],
              case .readable(let readThird) = detail.answers[2] else {
            Issue.record("the answers were not read back in the order given")
            return
        }
        #expect(readFirst == first)
        #expect(unreadableAt == answeredAt + 30)
        #expect(readThird == third)
        #expect(detail.summary == (try history.browser.sessionSummaries(offset: 0, limit: 1).first))
        #expect(detail.summary.score == QuizScore(correct: 2, answered: 3))
    }

    /// The plan comes back as saved when every verb type in it is playable.
    @Test func thePlanComesBackForSameSetupAgain() throws {
        let history = try RecordedHistory()
        let session = try history.play(.preset(.salim), plan: HistoryContainer.soundVerbsPlan(), startedAt: answeredAt,
                                       answers: [try SampleAnswers.parseAnswer(wrong: [], at: answeredAt)], endedAt: nil)
        let detail = try #require(try history.browser.sessionDetail(session.persistentModelID, playableTypes: everyType))
        let restored = try detail.restoredPlan.get()
        #expect(restored.plan == HistoryContainer.soundVerbsPlan())
        #expect(restored.dropped.isEmpty)
    }

    /// A verb type no longer playable is left out of the plan and reported.
    @Test func aVerbTypeNoLongerPlayableIsDroppedAndReported() throws {
        let history = try RecordedHistory()
        let session = try history.play(.preset(.salim), plan: HistoryContainer.soundVerbsPlan(), startedAt: answeredAt,
                                       answers: [try SampleAnswers.parseAnswer(wrong: [], at: answeredAt)], endedAt: nil)
        let detail = try #require(try history.browser.sessionDetail(session.persistentModelID, playableTypes: [.mudaaf]))
        let restored = try detail.restoredPlan.get()
        #expect(restored.plan.verbTypes == [.mudaaf])
        #expect(restored.dropped.map(\.axis) == [.verbType])
        #expect(restored.dropped.map(\.value) == ["salim"])
        #expect(detail.summary.quizType == .success(.identify))
    }

    /// A plan that can't be read says so, and the answers are still all there.
    @Test func anUnreadablePlanStillShowsTheAnswers() throws {
        let history = try RecordedHistory()
        let session = try history.play(.custom, plan: HistoryContainer.practicePlan(), startedAt: answeredAt,
                                       answers: [try SampleAnswers.parseAnswer(wrong: [], at: answeredAt)], endedAt: nil)
        session.plan = Data("not a plan".utf8)
        try history.context.save()
        let detail = try #require(try history.browser.sessionDetail(session.persistentModelID, playableTypes: everyType))
        guard case .failure(let error) = detail.restoredPlan else {
            Issue.record("a plan that isn't one was read back")
            return
        }
        #expect(error == .unreadable)
        #expect(detail.answers.count == 1)
    }

    /// After Delete my history the session is gone: no detail, never a stand-in.
    @Test func aSessionNoLongerSavedHasNoDetail() throws {
        let history = try RecordedHistory()
        let session = try history.play(.custom, plan: HistoryContainer.practicePlan(), startedAt: answeredAt,
                                       answers: [try SampleAnswers.parseAnswer(wrong: [], at: answeredAt)], endedAt: nil)
        let sessionID = session.persistentModelID
        try history.writer.deleteAllHistory()
        #expect(try history.browser.sessionDetail(sessionID, playableTypes: everyType) == nil)
    }
}
