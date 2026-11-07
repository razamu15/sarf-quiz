// A view that read the run is told when an intent changes what it read: every field an intent changes is observed.

import Observation
import Testing
@testable import SarfQuiz

/// Reads the run as a SwiftUI view does, then changes it, and expects whoever
/// read it to be told once.
///
/// Used by: the test below, once per field an intent changes.
@MainActor
private func expectTold(reading read: () -> Void, whenChanging change: () -> Void,
                        sourceLocation: SourceLocation = #_sourceLocation) async {
    await confirmation("the reader is told", sourceLocation: sourceLocation) { told in
        withObservationTracking(read, onChange: { told() })
        change()
    }
}

@Suite("What a view of the run is told") @MainActor
struct QuizRunObservationTests {
    /// Each field an intent sets tells a view that read it, so the screen redraws. The source is read as the
    /// app reads it, through what is read off it.
    @Test func everyFieldAnIntentChangesIsObserved() async throws {
        let run = try QuizRunSamples.handMadeRun(source: .given, questions: [try QuestionSamples.parseCard()])
        let typed = try QuestionSamples.produce()
        let missed = try QuizRunSamples.doerMissed()
        await expectTold(reading: { _ = run.droppedForSession },
                         whenChanging: { run.source = .drawnAtStart(droppedForSession: [.voice]) })
        await expectTold(reading: { _ = run.questions }, whenChanging: { run.questions.append(typed) })
        await expectTold(reading: { _ = run.answers }, whenChanging: { run.answers.append(missed) })
        await expectTold(reading: { _ = run.currentIndex }, whenChanging: { run.currentIndex = 1 })
        await expectTold(reading: { _ = run.submission }, whenChanging: { run.submission = .typed(text: "يَنْصُرَ") })
        await expectTold(reading: { _ = run.endedAt }, whenChanging: { run.endedAt = QuizRunSamples.nineThirty })
    }
}
