// A recorder for tests that keeps a line for each thing a run tells it, and what it was told.

import Foundation
@testable import SarfQuiz

/// A recorder that keeps a line for each thing it is told, in order:
/// "open custom", "record parse", "close". Beside the lines it keeps the plans
/// opened with, the answers recorded and every date told, each in order.
///
/// Used by: QuizRunTests (a run keeps the recorder it was given),
/// SessionRecorderTests (the three calls, in order), RunConcurrencyTests (a
/// recorder is on the main actor), QuizRunStartTests (a start opens the session),
/// QuizRunAnsweringTests (each answer recorded at once, the session closed),
/// WeakSpotDrillTests (a weak spot's drill opens as drillTheWeakSpot).
final class RecorderKeepingALog: SessionRecorder {
    private(set) var log: [String] = []

    /// The plan each session opened with.
    private(set) var plansOpened: [QuizPlan] = []

    /// Each answer, as it was recorded.
    private(set) var answersRecorded: [Answer] = []

    /// Every date told: a start, then each answer's, then an end.
    private(set) var datesTold: [Date] = []

    func open(_ sessionKind: SessionKind, plan: QuizPlan, startedAt: Date) {
        log.append("open \(sessionKind.rawValue)")
        plansOpened.append(plan)
        datesTold.append(startedAt)
    }

    func record(_ answer: Answer) {
        log.append("record \(answer.question.category.rawValue)")
        answersRecorded.append(answer)
        datesTold.append(answer.answeredAt)
    }

    func close(endedAt: Date) {
        log.append("close")
        datesTold.append(endedAt)
    }
}
