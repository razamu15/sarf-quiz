// A run started for a screen's preview, its cards asking the doer by pronoun.

#if DEBUG
import Foundation
import SarfQuiz

// CHOICE: only in a debug build, in the app, never in SarfQuiz: a preview has no
// settings to read, and no shipped caller can start a run without naming the style.
// FUTURE FIX, previews name the doer style: the Quiz and Results screens' previews
// start their runs this way; once they pass `doerQuestionStyle:` themselves, this goes.
extension QuizRun {
    /// A drawn run whose cards ask the doer by pronoun.
    ///
    /// Used by: the Quiz and Results screens' previews; the app's tests that draw a run.
    static func start(drawingFrom pool: WordPool, as sessionKind: SessionKind, recorder: any SessionRecorder,
                      random: some RandomSource, now: @escaping () -> Date) -> QuizRun? {
        start(drawingFrom: pool, as: sessionKind, doerQuestionStyle: .pronoun, recorder: recorder, random: random,
              now: now)
    }
}
#endif
