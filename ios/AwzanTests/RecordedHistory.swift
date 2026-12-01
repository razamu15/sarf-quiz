// A saved history in memory written by the real writer from real answers, with the stats and the history browser that read it.

import Foundation
import SarfQuiz
import SwiftData
@testable import Awzan

/// A saved history in memory, written through HistoryService from whole answers,
/// so what is read back can be decoded. An answer this version can't read is
/// added by hand. Keep it in a local while its stats or browser are read: the
/// store goes with it, and a read after that stops the test process.
///
///     let history = try RecordedHistory()
///     let session = try history.play(.custom, plan: plan, startedAt: t, answers: [parseAnswer], endedAt: t + 60)
///     try history.browser.sessionSummaries(offset: 0, limit: 20)
///
/// Used by: the confusion pair, session summary and session detail tests.
@MainActor
final class RecordedHistory {
    /// Kept for as long as the history is read: the context lives in it.
    let container: ModelContainer
    let writer: HistoryService
    let stats: StatsService
    let browser: HistoryBrowser

    init() throws {
        container = try HistoryContainer.inMemory()
        writer = HistoryService(context: container.mainContext)
        stats = StatsService(context: container.mainContext, calendar: try LocalClock.calendar(LocalClock.utc))
        browser = HistoryBrowser(context: container.mainContext)
    }

    var context: ModelContext { container.mainContext }

    /// One session played through the writer: opened, each answer recorded, and
    /// closed at `endedAt`, or left open when it is nil, as when the app is closed in it.
    ///
    /// Used by: the confusion pair, session summary and session detail tests.
    @discardableResult
    func play(_ sessionKind: SessionKind, plan: QuizPlan, startedAt: Date, answers: [Answer],
              endedAt: Date?) throws -> SavedSession {
        let session = try writer.openSession(sessionKind, plan: plan, startedAt: startedAt)
        for answer in answers {
            try writer.record(answer, in: session)
        }
        if let endedAt {
            try writer.closeSession(session, endedAt: endedAt)
        }
        return session
    }

    /// Adds to `session` an answer this version can't read, with one row per verdict.
    ///
    /// Used by: the confusion pair, session summary and session detail tests.
    func addUnreadableAnswer(to session: SavedSession, verdicts: [(category: JudgementCategory, isCorrect: Bool)],
                             at answeredAt: Date) throws {
        let savedAnswer = SavedAnswer(answer: HandBuiltHistory.answerBytes, answeredAt: answeredAt)
        context.insert(savedAnswer)
        session.savedAnswers.append(savedAnswer)
        for verdict in verdicts {
            let savedVerdict = SavedVerdict(wordSpec: try HistoryContainer.presentActiveShe(), quizType: .identify,
                                            judgementCategory: verdict.category, isCorrect: verdict.isCorrect,
                                            answeredAt: answeredAt)
            context.insert(savedVerdict)
            savedAnswer.savedVerdicts.append(savedVerdict)
        }
        try context.save()
    }
}
