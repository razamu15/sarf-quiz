// A recorder for tests that keeps a line for each thing a run tells it.

import Foundation
@testable import SarfQuiz

/// A recorder that keeps a line for each thing it is told, in order:
/// "open custom", "record parse", "close".
///
/// Used by: QuizRunTests (a run keeps the recorder it was given),
/// SessionRecorderTests (the three calls, in order), RunConcurrencyTests (a
/// recorder is on the main actor).
final class RecorderKeepingALog: SessionRecorder {
    private(set) var log: [String] = []

    func open(_ sessionKind: SessionKind, plan: QuizPlan, startedAt: Date) {
        log.append("open \(sessionKind.rawValue)")
    }

    func record(_ answer: Answer) {
        log.append("record \(answer.question.category.rawValue)")
    }

    func close(endedAt: Date) {
        log.append("close")
    }
}
