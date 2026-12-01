// The history screens' reads: saved sessions a page at a time, newest first, and one session's outline and answers.

import Foundation
import SarfCore
import SarfQuiz
import SwiftData

// CHOICE: a reader of its own, beside StatsService. A session's score counts
// questions where accuracy counts verdict rows, and it reads answers and plans
// back whole, against the verb types playable now, where the stats need a calendar
// and decode nothing but mistakes.
/// Reads saved sessions back for the history screens: a page of summaries,
/// newest first; one session's summary and plan; and its answers as they were
/// asked, a page at a time.
///
///     browser.sessionSummaries(offset: 0, limit: 20)     the newest 20
///     browser.sessionOutline(summary.sessionID, playableTypes: appModel.playableTypes)
///     browser.sessionAnswers(summary.sessionID, offset: 0, limit: 30)
///
/// Used by: the history browser tests; the History list and session screens'
/// models, through AppModel+HistoryBrowser.
@MainActor struct HistoryBrowser {
    private let context: ModelContext

    init(context: ModelContext) {
        self.context = context
    }

    // CHOICE: paged by offset and limit, as a FetchDescriptor pages. An offset only
    // shifts if a session is saved between two pages, and none can be: a quiz covers
    // the whole app while it runs.
    /// Up to `limit` saved sessions, newest first by when they started, after the
    /// first `offset`. Empty past the last page; `StatsService.sessionCount` says how
    /// many there are. A session with no answers is never listed.
    ///
    ///     offset 0, limit 20    →   the newest 20
    ///     offset 20, limit 20   →   the 20 before them
    ///
    /// Used by: the History list model.
    func sessionSummaries(offset: Int, limit: Int) throws -> [SessionSummary] {
        precondition(offset >= 0, "a page from offset \(offset)")
        precondition(limit >= 1, "a page of \(limit) sessions")
        var page = FetchDescriptor<SavedSession>(
            predicate: #Predicate { !$0.savedAnswers.isEmpty },
            sortBy: [SortDescriptor(\.startedAt, order: .reverse)])
        page.fetchOffset = offset
        page.fetchLimit = limit
        return try context.fetch(page).map(summary(of:))
    }

    /// One saved session in full: its summary, every answer read back in the order
    /// given, and its plan checked against `playableTypes`, for Same setup again.
    /// Nil when no saved session has this id, as after Delete my history.
    ///
    /// Used by: SessionDetailTests. The session screen reads sessionOutline and
    /// sessionAnswers instead, so a long session is decoded a page at a time.
    func sessionDetail(_ sessionID: PersistentIdentifier, playableTypes: [VerbType]) throws -> SessionDetail? {
        guard let session = try savedSession(sessionID) else { return nil }
        let answers = session.savedAnswers.sorted { $0.answeredAt < $1.answeredAt }.map { $0.read() }
        return SessionDetail(summary: try summary(of: session), answers: answers,
                             restoredPlan: Self.restoredPlan(of: session, playableTypes: playableTypes))
    }

    /// One saved session without its answers: its summary, and its plan checked
    /// against `playableTypes`, for Same setup again. Nil when no saved session has
    /// this id, as after Delete my history.
    ///
    /// Used by: the session screen's model, as it opens.
    func sessionOutline(_ sessionID: PersistentIdentifier, playableTypes: [VerbType]) throws -> SessionOutline? {
        guard let session = try savedSession(sessionID) else { return nil }
        return SessionOutline(summary: try summary(of: session),
                              restoredPlan: Self.restoredPlan(of: session, playableTypes: playableTypes))
    }

    // CHOICE: fetched as SavedAnswer rows by their session, so a page decodes only
    // its own answers. Answers given at one instant keep the store's order.
    /// Up to `limit` of a session's answers, each read back, in the order given,
    /// after the first `offset`. Empty past the last page, and for a session no
    /// longer saved; its summary's score says how many there are.
    ///
    ///     offset 0, limit 30    →   the first 30 asked
    ///     offset 30, limit 30   →   the next 30
    ///
    /// Used by: the session screen's model, a page at a time.
    func sessionAnswers(_ sessionID: PersistentIdentifier, offset: Int, limit: Int) throws -> [SavedAnswerReading] {
        precondition(offset >= 0, "a page from offset \(offset)")
        precondition(limit >= 1, "a page of \(limit) answers")
        var page = FetchDescriptor<SavedAnswer>(
            predicate: #Predicate { $0.savedSession?.persistentModelID == sessionID },
            sortBy: [SortDescriptor(\.answeredAt)])
        page.fetchOffset = offset
        page.fetchLimit = limit
        return try context.fetch(page).map { $0.read() }
    }

    /// The saved session with this id, or nil when there is none.
    ///
    /// Used by: sessionDetail(_:playableTypes:), sessionOutline(_:playableTypes:).
    private func savedSession(_ sessionID: PersistentIdentifier) throws -> SavedSession? {
        var match = FetchDescriptor<SavedSession>(predicate: #Predicate { $0.persistentModelID == sessionID })
        match.fetchLimit = 1
        return try context.fetch(match).first
    }

    /// One saved session as the list shows it.
    ///
    /// Used by: sessionSummaries(offset:limit:), sessionDetail(_:playableTypes:),
    /// sessionOutline(_:playableTypes:).
    private func summary(of session: SavedSession) throws -> SessionSummary {
        let sessionKind: SavedSessionKind
        if let known = SessionKind(rawValue: session.sessionKind) {
            sessionKind = .known(known)
        } else {
            sessionKind = .unknown(rawValue: session.sessionKind)
        }
        // CHOICE: read back with every verb type offered, since the quiz type doesn't
        // depend on which are playable.
        let quizType = Self.restoredPlan(of: session, playableTypes: VerbType.allCases).map(\.plan.quizType)
        return SessionSummary(sessionID: session.persistentModelID, sessionKind: sessionKind,
                              startedAt: session.startedAt, endedAt: session.endedAt, quizType: quizType,
                              score: try score(of: session.persistentModelID))
    }

    // CHOICE: counted from the saved rows, so an answer this version can't read
    // still counts. A question is right when every row of it is, as grade() decides.
    // CHOICE: counted by the store, so no answer or row is loaded to be counted.
    /// A session's questions answered, and how many had no row wrong.
    ///
    ///     five parse cards, one with its doer row wrong   →   4 of 5
    ///
    /// Used by: summary(of:).
    private func score(of sessionID: PersistentIdentifier) throws -> QuizScore {
        let answered = try context.fetchCount(FetchDescriptor<SavedAnswer>(
            predicate: #Predicate { $0.savedSession?.persistentModelID == sessionID }))
        let missed = try context.fetchCount(FetchDescriptor<SavedAnswer>(
            predicate: #Predicate { answer in
                answer.savedSession?.persistentModelID == sessionID && answer.savedVerdicts.contains { !$0.isCorrect }
            }))
        return QuizScore(correct: answered - missed, answered: answered)
    }

    /// A session's saved plan read back against `playableTypes`, or why it can't be.
    ///
    /// Used by: sessionDetail(_:playableTypes:), sessionOutline(_:playableTypes:), summary(of:).
    private static func restoredPlan(of session: SavedSession,
                                     playableTypes: [VerbType]) -> Result<RestoredPlan, PlanRestoreError> {
        do {
            return .success(try QuizPlan.restore(from: session.plan, playableTypes: playableTypes))
        } catch let error as PlanRestoreError {
            return .failure(error)
        } catch {
            preconditionFailure("QuizPlan.restore throws only a PlanRestoreError, not \(error)")
        }
    }
}
