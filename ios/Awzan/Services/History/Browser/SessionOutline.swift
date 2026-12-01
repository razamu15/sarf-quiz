// One saved session without its answers: its summary, and its plan read back for Same setup again.

import SarfQuiz

// CHOICE: a value of its own beside SessionDetail, so a session's screen opens on
// its summary and plan and reads its answers a page at a time: an endless session
// can hold hundreds.
/// One saved session without its answers, for the top of the session screen.
///
///     summary        Sound verbs · 4 of 5
///     restoredPlan   success(the plan, dropped [verbType "naqis_mixed"])    Same setup again
///
/// Used by: HistoryBrowser.sessionOutline (makes it), the session screen's model.
struct SessionOutline: Sendable {
    let summary: SessionSummary

    /// The session's plan checked against the verb types playable now, with what
    /// had to be left out; or why it can't be read back at all.
    let restoredPlan: Result<RestoredPlan, PlanRestoreError>
}
