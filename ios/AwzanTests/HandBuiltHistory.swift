// A saved history built by hand in an in-memory store, through the records' own inits, so a stat reads exactly the rows a test names.

import Foundation
import SarfCore
import SarfQuiz
import SwiftData
@testable import Awzan

/// A saved history in memory, written straight through the records' inits. Every
/// row `saveSession` writes is of تَنْصُرُ; only the session's kind and start, each
/// answer's time and each row's category and verdict vary. `saveRows` writes rows of
/// any word and quiz type.
///
///     let history = try HandBuiltHistory()
///     try history.saveSession(.preset(.salim), startedAt: t, answers: [.parseCard(at: t, wrong: [.doer])])
///     try history.stats(calendar).storedQuestionCount()        // 1
///
/// Used by: the stats tests, SavedAnswerReadTests, ResultsStreakTests.
@MainActor
final class HandBuiltHistory {
    /// Kept for as long as the history is read: the context lives in it.
    let container: ModelContainer
    private let wordSpec: WordSpec

    /// Stands in for an encoded `Answer`: no stat reads it.
    static let answerBytes = Data(#"{"an":"encoded answer"}"#.utf8)

    init() throws {
        container = try HistoryContainer.inMemory()
        wordSpec = try HistoryContainer.presentActiveShe()
    }

    var context: ModelContext { container.mainContext }

    /// The stats over this history, with days read in `calendar`'s time zone. Keep
    /// the history in a local while they are read: the store goes with it, and a
    /// read after that stops the test process.
    ///
    /// Used by: every stats test, ResultsStreakTests.
    func stats(_ calendar: Calendar) -> StatsService {
        StatsService(context: context, calendar: calendar)
    }

    /// Saves one session holding these answers, each with a row per verdict.
    ///
    /// Used by: every stats test, `saveTally`.
    @discardableResult
    func saveSession(_ sessionKind: SessionKind, startedAt: Date, answers: [HandBuiltAnswer]) throws -> SavedSession {
        let session = SavedSession(sessionKind: sessionKind,
                                   plan: try JSONEncoder().encode(HistoryContainer.practicePlan()),
                                   startedAt: startedAt)
        context.insert(session)
        for answer in answers {
            let savedAnswer = SavedAnswer(answer: Self.answerBytes, answeredAt: answer.answeredAt)
            context.insert(savedAnswer)
            session.savedAnswers.append(savedAnswer)
            for verdict in answer.verdicts {
                let savedVerdict = SavedVerdict(wordSpec: wordSpec, quizType: .identify,
                                                judgementCategory: verdict.category, isCorrect: verdict.isCorrect,
                                                answeredAt: answer.answeredAt)
                context.insert(savedVerdict)
                savedAnswer.savedVerdicts.append(savedVerdict)
            }
        }
        try context.save()
        return session
    }

    /// Saves one Practice session of these rows, each an answer of its own, of its
    /// own word and quiz type.
    ///
    /// Used by: the breakdown, weak spot and quiz type tests.
    func saveRows(_ rows: [HandBuiltRow], startedAt: Date) throws {
        let session = SavedSession(sessionKind: .custom,
                                   plan: try JSONEncoder().encode(HistoryContainer.practicePlan()),
                                   startedAt: startedAt)
        context.insert(session)
        for row in rows {
            let savedAnswer = SavedAnswer(answer: Self.answerBytes, answeredAt: row.answeredAt)
            context.insert(savedAnswer)
            session.savedAnswers.append(savedAnswer)
            let savedVerdict = SavedVerdict(wordSpec: row.wordSpec, quizType: row.quizType,
                                            judgementCategory: row.judgementCategory, isCorrect: row.isCorrect,
                                            answeredAt: row.answeredAt)
            context.insert(savedVerdict)
            savedAnswer.savedVerdicts.append(savedVerdict)
        }
        try context.save()
    }

    /// Saves one Practice session of `correct + wrong` answers of one row each, all
    /// in one category: 143 right and 107 wrong is mood at 143 of 250.
    ///
    /// Used by: WeakestCategoryTests, OverallAccuracyTests.
    func saveTally(_ category: JudgementCategory, correct: Int, wrong: Int, at answeredAt: Date) throws {
        let answers = (0..<correct).map { _ in HandBuiltAnswer.one(category, true, at: answeredAt) }
            + (0..<wrong).map { _ in HandBuiltAnswer.one(category, false, at: answeredAt) }
        try saveSession(.custom, startedAt: answeredAt, answers: answers)
    }
}
