// What every random source must be: a generator the standard shuffles take, and safe to hand to another thread.

import Testing
@testable import SarfQuiz

/// A source that steps through a fixed sequence: not random, but the same on
/// every run.
///
/// Used by: the tests below.
private struct SteppingSource: RandomSource {
    private var state: UInt64 = 0

    mutating func next() -> UInt64 {
        state &+= 0x9E37_79B9_7F4A_7C15
        return state
    }
}

/// Compiles only for a Sendable type.
///
/// Used by: everySourceIsSendable below.
private func requireSendable<Value: Sendable>(_: Value.Type) {}

/// Compiles only while every RandomSource is Sendable.
///
/// Used by: aSourceCanBeHandedToAnotherThread.
private func everySourceIsSendable<Source: RandomSource>(_: Source.Type) {
    requireSendable(Source.self)
}

@Suite("Random sources")
struct RandomSourceTests {
    /// The standard shuffle and pick take a source as they are, and two sources
    /// in the same state give the same order.
    @Test func theStandardShufflesTakeASource() {
        let options = ["تُنْصَرَ", "تُنْصَرُ", "نُصِرَتْ", "تَنْصُرْ"]
        var first = SteppingSource()
        var second = SteppingSource()
        #expect(options.shuffled(using: &first) == options.shuffled(using: &second))
        #expect(options.randomElement(using: &first) == options.randomElement(using: &second))
    }

    /// The pool draws off the main thread, so a source must be able to go there.
    @Test func aSourceCanBeHandedToAnotherThread() {
        everySourceIsSendable(SteppingSource.self)
    }
}
