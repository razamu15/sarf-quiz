// A saved session: its kind kept as its raw value, its plan kept as the plan's own JSON.

import Foundation
import SarfCore
import SarfQuiz
import Testing
@testable import Awzan

@Suite("Saved sessions")
struct SavedSessionTests {
    /// What started a session is saved under the kind's own raw value. SessionKindTests reads each back, case by case.
    @Test func theKindIsSavedAsItsRawValue() throws {
        let plan = try JSONEncoder().encode(HistoryContainer.soundVerbsPlan())
        let saved: [(SessionKind, String)] = [
            (.preset(.salim), "salim"), (.preset(.mutall), "mutall"), (.preset(.mazeed), "mazeed"),
            (.coveredMix, "coveredMix"), (.custom, "custom"), (.endless, "endless"), (.replay, "replay"), (.drillTheMisses, "drillTheMisses"),
            (.drillTheWeakSpot, "drillTheWeakSpot"),
        ]
        for (kind, name) in saved {
            let session = SavedSession(sessionKind: kind, plan: plan, startedAt: HistoryContainer.answeredAt)
            #expect(session.sessionKind == name)
        }
    }

    /// The plan is kept byte for byte, and comes back through the one way a plan is read.
    @Test func thePlanIsKeptAsGivenAndRestoresToTheSamePlan() throws {
        let plan = HistoryContainer.soundVerbsPlan()
        let bytes = try JSONEncoder().encode(plan)
        let session = SavedSession(sessionKind: .preset(.salim), plan: bytes, startedAt: HistoryContainer.answeredAt)
        #expect(session.plan == bytes)

        let restored = try QuizPlan.restore(from: session.plan, playableTypes: VerbType.allCases)
        #expect(restored.plan == plan)
        #expect(restored.dropped.isEmpty)
    }

    /// A session that has just begun has not ended, and holds no answers yet.
    @Test func aNewSessionHasNotEnded() throws {
        let session = SavedSession(sessionKind: .custom, plan: try JSONEncoder().encode(HistoryContainer.soundVerbsPlan()),
                                   startedAt: HistoryContainer.answeredAt)
        #expect(session.startedAt == HistoryContainer.answeredAt)
        #expect(session.endedAt == nil)
        #expect(session.savedAnswers.isEmpty)
    }
}
