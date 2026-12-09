// A random source for tests that steps through a fixed sequence, so every run gets the same numbers.

@testable import SarfQuiz

/// A source that steps through a fixed sequence: the same numbers on every run.
///
/// Used by: QuizRunTests, QuestionSourceTests, QuestionStreamTests (each makes a
/// stream with it), QuestionStreamNextTests (a new stream draws from it),
/// RandomSourceTests (the standard shuffles take it).
struct SteppingRandomSource: RandomSource {
    var state: UInt64 = 0

    mutating func next() -> UInt64 {
        state &+= 0x9E37_79B9_7F4A_7C15
        return state
    }
}
