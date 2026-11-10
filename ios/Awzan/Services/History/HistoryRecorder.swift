// The app's recorder for one quiz run: it saves the session, each answer as it is given, and when it ended.

import Foundation
import os
import SarfQuiz

// ACCEPTED TRADE-OFF: a save that fails is logged and the run goes on, as if it
// had been saved. The student isn't told. Nothing is rolled back, so what failed
// to save stays in the context and the next save tries it again. The cost: until
// a save goes through, the app's one context holds answers that aren't on disk,
// so a read through it counts them, and a relaunch takes them away.
// FUTURE FIX, reads after a failed save: the first fetch through a context whose
// saves failed returns each failed save's rows again (300 rows for a run of 40),
// rolled back or not. Home could read through a context of its own.
/// Saves one run's history through the history service, as the run tells it.
/// A new one for each run.
///
///     open     custom · the plan · 21:30     a session, not saved until its first answer
///     record   the answer for تَنْصُرُ         saved at once: the answer and a row per verdict
///     close    21:42                         its end saved; nothing, if nothing was answered
///
/// Used by: the quiz cover's run starter, which makes one for each run it
/// starts; HistoryRecorderTests.
@MainActor final class HistoryRecorder: SessionRecorder {
    // CHOICE: three cases, not a `SavedSession?`, so "not opened yet" and
    // "couldn't be opened" are not both nil.
    /// Where this run's session stands in the store.
    private enum SessionState {
        /// The run has not opened its session yet.
        case notOpenedYet
        /// The session, saved with its first answer.
        case opened(SavedSession)
        /// The history service couldn't make the session, so nothing of the run is saved.
        case couldNotOpen
    }

    private let history: HistoryService
    private var sessionState: SessionState

    /// Where a failed save is written, for whoever reads the device's log.
    private static let log = Logger(subsystem: "com.awzan.Awzan", category: "history")

    init(history: HistoryService) {
        self.history = history
        self.sessionState = .notOpenedYet
    }

    /// Keeps the session the history service makes, unsaved until its first
    /// answer.
    ///
    /// Used by: QuizRun, as it starts.
    func open(_ sessionKind: SessionKind, plan: QuizPlan, startedAt: Date) {
        // CHOICE: this stop, and record's and close's before an open, stop the app
        // rather than log: a run always opens first, and each run gets a new recorder.
        guard case .notOpenedYet = sessionState else {
            preconditionFailure("a history recorder was opened twice: each run gets its own")
        }
        do {
            sessionState = .opened(try history.openSession(sessionKind, plan: plan, startedAt: startedAt))
        } catch {
            sessionState = .couldNotOpen
            Self.log.error("""
                A \(sessionKind.rawValue, privacy: .public) session couldn't be opened, so none of its answers \
                will be saved: \(String(describing: error), privacy: .public)
                """)
        }
    }

    /// Saves the answer at once, with a row per verdict.
    ///
    /// Used by: QuizRun, as each answer is graded.
    func record(_ answer: Answer) {
        switch sessionState {
        case .notOpenedYet:
            preconditionFailure("record(_:) before the run opened its session")
        case .opened(let session):
            do {
                try history.record(answer, in: session)
            } catch {
                Self.log.error("An answer couldn't be saved; the run goes on: \(String(describing: error), privacy: .public)")
            }
        case .couldNotOpen:
            // Already logged at open.
            break
        }
    }

    /// Saves when the session ended. A session with no answers was never
    /// saved, and stays that way.
    ///
    /// Used by: QuizRun, as it ends.
    func close(endedAt: Date) {
        switch sessionState {
        case .notOpenedYet:
            preconditionFailure("close(endedAt:) before the run opened its session")
        case .opened(let session):
            do {
                try history.closeSession(session, endedAt: endedAt)
            } catch {
                Self.log.error("A session's end couldn't be saved: \(String(describing: error), privacy: .public)")
            }
        case .couldNotOpen:
            // Already logged at open.
            break
        }
    }
}
