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
        for verdict in Self.verdicts(of: answer) {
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
    /// Deletes every saved session, answer and verdict. Settings are not touched.
    ///
    /// Used by: More's Delete my history.
    func deleteAllHistory() throws {
        // CHOICE: deleted record by record. The batch delete, `delete(model:)`, throws
        // on the links between these records.
        for verdict in try context.fetch(FetchDescriptor<SavedVerdict>()) {
            context.delete(verdict)
        }
        for answer in try context.fetch(FetchDescriptor<SavedAnswer>()) {
            context.delete(answer)
        }
        for session in try context.fetch(FetchDescriptor<SavedSession>()) {
            context.delete(session)
        }
        try context.save()
    }

    // FUTURE FIX, Answer.verdicts: read `answer.verdicts` instead once Answer has it,
    // and delete this, which repeats its rule.
    /// Each verdict in an answer and what it counts toward: one per parse row, or
    /// one for the whole question.
    ///
    ///     the parse card for تَنْصُرُ    form ✓ · tense ✓ · mood ✓ · voice ✓ · doer ✕
    ///     مُسْتَخْرَج, which noun?        derivedKind ✓
    ///
    /// Used by: `record`.
    private static func verdicts(of answer: Answer) -> [(category: JudgementCategory, isCorrect: Bool)] {
        switch answer.given {
        case .parse(let rows):
            return rows.map { (JudgementCategory($0.axis), $0.isCorrect) }
        case .choice, .typed:
            guard let category = JudgementCategory(answer.question.category) else {
                preconditionFailure("a \(answer.question.category) question answered as a whole")
            }
            return [(category, answer.isCorrect)]
        }
    }
}
