// A recorder that keeps nothing a run tells it: for tests and previews.

import Foundation

/// Takes everything a run tells it and keeps none of it, so a test or a preview
/// can play a quiz without a store.
///
/// Used by: tests, SwiftUI previews.
public struct NoHistoryRecorder: SessionRecorder {
    public init() {}

    public func open(_ sessionKind: SessionKind, plan: QuizPlan, startedAt: Date) {}
    public func record(_ answer: Answer) {}
    public func close(endedAt: Date) {}
}
