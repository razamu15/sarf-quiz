// One saved session in full: its summary, every answer in the order given, and its plan read back for Same setup again.

import SarfQuiz

/// One saved session in full, for the session screen.
///
///     summary        Sound verbs · 4 of 5
///     answers        readable(تَنْصُرُ's card) · unreadable(answeredAt: 21:31) · …    in the order given
///     restoredPlan   success(the plan, dropped [verbType "naqis_mixed"])            Same setup again
///
/// Used by: HistoryBrowser.sessionDetail (makes it), SessionDetailTests.
struct SessionDetail: Sendable {
    let summary: SessionSummary

    /// Every answer of the session, in the order given. One this version can't read
    /// keeps its place.
    let answers: [SavedAnswerReading]

    /// The session's plan checked against the verb types playable now, with what
    /// had to be left out; or why it can't be read back at all.
    let restoredPlan: Result<RestoredPlan, PlanRestoreError>
}
