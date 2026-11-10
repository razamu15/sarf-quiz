// What a process an exit test stopped wrote to standard error, as text.

// The iOS simulator has no exit tests, so this is for `swift test` on the Mac only.
#if os(macOS)
import Testing

// CHOICE: each stop test reads the message, so it passes only when the app
// stops for its own reason, not for some other crash.
/// What a stopped child process wrote to standard error, as text, so a test can
/// check the app stopped for the reason it expected.
///
/// Used by: the stop tests of grading (GradingStopTests, AnswerVerdictsTests), the
/// builders (SingleCorrectTests, ProduceQuestionStopTests, FromMeaningQuestionTests,
/// DerivedPickQuestionTests, DerivedQuestionPartsTests, ParseQuestionTests,
/// ParseReadingsTests), the run (QuizRunStopTests) and the cover (QuizCoverStopTests).
func standardError(_ result: ExitTest.Result?) -> String {
    String(decoding: result?.standardErrorContent ?? [], as: UTF8.self)
}
#endif
