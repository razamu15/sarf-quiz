// One saved session as the history list shows it: what started it, when, its quiz type and its score in questions.

import Foundation
import SarfQuiz
import SwiftData

/// One saved session, as the history list shows it.
///
///     sessionKind   known(.preset(.salim))       Sound verbs
///     startedAt     2026-11-04 21:30
///     endedAt       2026-11-04 21:34             nil when the app was closed in it
///     quizType      success(.identify)           Break down the word
///     score         4 of 5                       a parse card is one question
///
/// Whether a session was stopped before its last question is not here: it isn't
/// saved. Quitting and finishing both save `endedAt`.
///
/// Used by: HistoryBrowser (makes it), SessionDetail, the history list.
struct SessionSummary: Equatable, Sendable {
    /// The saved session's id, to open its detail with.
    let sessionID: PersistentIdentifier

    let sessionKind: SavedSessionKind
    let startedAt: Date

    /// When Results appeared or the student quit. Nil for a session the app was
    /// closed in.
    let endedAt: Date?

    /// The quiz type of the session's saved plan, or why the plan can't be read.
    let quizType: Result<QuizType, PlanRestoreError>

    // ACCEPTED TRADE-OFF, two units: this counts questions, so a parse card is one,
    // right only if every row is: the score Results showed. Every count the stats
    // show counts questions too; only accuracy and the groupings count verdict rows,
    // where the same card is up to seven answers.
    /// The questions right out of the questions answered, counted from the saved
    /// rows, so an answer this version can't read still counts.
    let score: QuizScore
}
