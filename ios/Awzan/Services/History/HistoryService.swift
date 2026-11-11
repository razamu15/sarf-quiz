// The one writer of saved history: it opens a session, saves each answer as it is given, closes it, and deletes it all.

import Foundation
import SarfQuiz
import SwiftData

/// The one writer of saved history. It reads no setting, so no flag can stop
/// history being kept.
///
///     let session = try history.openSession(.preset(.salim), plan: plan, startedAt: now)
///     try history.record(answer, in: session)     // saved at once: one answer, a row per verdict
///     try history.closeSession(session, endedAt: now)
///
/// Used by: the quiz run (through the recorder it is given), More's Delete my
/// history, the history tests.
@MainActor final class HistoryService {
    private let context: ModelContext

    init(context: ModelContext) {
        self.context = context
    }

    // CHOICE: the session is returned unsaved; `record` saves it with its first answer.
    /// A session about to begin. It is saved with its first answer, so one with
    /// none is never saved.
    ///
    /// Used by: the quiz run, as it starts.
    func openSession(_ sessionKind: SessionKind, plan: QuizPlan, startedAt: Date) throws -> SavedSession {
        SavedSession(sessionKind: sessionKind, plan: try JSONEncoder().encode(plan), startedAt: startedAt)
    }

    /// Saves one answer and a row for each of its verdicts, at once, so a run the
    /// app is killed in keeps every answer given. The parse card for تَنْصُرُ is one
    /// saved answer and five rows.
    ///
    /// Used by: the quiz run, after each answer is graded.
    func record(_ answer: Answer, in session: SavedSession) throws {
        // Encoded before anything is inserted, so a failed encode leaves no session without answers.
        let encodedAnswer = try JSONEncoder().encode(answer)
        if session.savedAnswers.isEmpty {
            context.insert(session)
        }
        let savedAnswer = SavedAnswer(answer: encodedAnswer, answeredAt: answer.answeredAt)
        context.insert(savedAnswer)
        session.savedAnswers.append(savedAnswer)
        for verdict in answer.verdicts {
            let savedVerdict = SavedVerdict(wordSpec: answer.question.wordSpec, quizType: answer.question.quizType,
                                            judgementCategory: verdict.category, isCorrect: verdict.isCorrect,
                                            answeredAt: answer.answeredAt)
            context.insert(savedVerdict)
            savedAnswer.savedVerdicts.append(savedVerdict)
        }
        try context.save()
    }

    /// Sets `endedAt` when Results appears or the student quits. A session with
    /// no answers was never saved, and is left that way.
    ///
    /// Used by: the quiz run, at Results or on quitting.
    func closeSession(_ session: SavedSession, endedAt: Date) throws {
        guard !session.savedAnswers.isEmpty else { return }
        session.endedAt = endedAt
        try context.save()
    }

    // CHOICE: each type is deleted by its type, though the sessions' cascades would
    // reach the rest, so a row whose link broke can't outlive the delete.
    // CHOICE: the delete runs in a context of its own, saved or dropped whole, so a
    // save that fails leaves nothing marked deleted in the shared context, where every
    // read would find the history gone and the next save would delete it.
    /// Deletes every saved session, answer and verdict. Settings are not touched.
    /// A delete that fails changes nothing: every read after it still finds what
    /// is stored.
    ///
    /// Used by: More's Delete my history.
    func deleteAllHistory() throws {
        let deleting = ModelContext(context.container)
        // CHOICE: deleted record by record. The batch delete, `delete(model:)`, throws
        // on the links between these records.
        for verdict in try deleting.fetch(FetchDescriptor<SavedVerdict>()) {
            deleting.delete(verdict)
        }
        for answer in try deleting.fetch(FetchDescriptor<SavedAnswer>()) {
            deleting.delete(answer)
        }
        for session in try deleting.fetch(FetchDescriptor<SavedSession>()) {
            deleting.delete(session)
        }
        try deleting.save()
    }
}
