// What a run tells as it goes: that a session began, each answer the moment it is given, and that the session ended.

import Foundation

// CHOICE: none of the three throws. The run can do nothing about a save that
// failed, so what one does is the recorder's to decide.
/// Where a run's history goes, as it happens. The run tells it three things and
/// knows nothing of how they are kept.
///
///     open     custom · the plan · 21:30       when the run starts
///     record   the answer for تَنْصُرُ          the moment it is graded
///     close    21:42                           when Results appears, or the student quits
///
/// A run the app is killed in is never closed. A session with no answers was
/// never saved, so closing it keeps nothing.
///
/// Used by: QuizRun (tells it), the app's history recorder (saves through the
/// history service), NoHistoryRecorder (tests and previews).
@MainActor
public protocol SessionRecorder {
    /// A session begins: what started it, its plan, and when.
    func open(_ sessionKind: SessionKind, plan: QuizPlan, startedAt: Date)

    /// One answer, the moment it is graded.
    func record(_ answer: Answer)

    /// The session is over: Results appeared, or the student quit.
    func close(endedAt: Date)
}
