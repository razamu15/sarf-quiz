// What a process an exit test stopped wrote to standard error, as text.

// The iOS simulator has no exit tests, so this is for `swift test` on the Mac only.
#if os(macOS)
import Testing

/// What a stopped child process wrote to standard error, as text, so a test can
/// check the app stopped for the reason it expected.
///
/// Used by: GradingStopTests, AnswerVerdictsTests, SingleCorrectTests.
func standardError(_ result: ExitTest.Result?) -> String {
    String(decoding: result?.standardErrorContent ?? [], as: UTF8.self)
}
#endif
