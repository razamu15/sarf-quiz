// What every random source must be: a generator the standard shuffles take, and safe to hand to another thread.

import Testing
@testable import SarfQuiz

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
        var first = SteppingRandomSource()
        var second = SteppingRandomSource()
        #expect(options.shuffled(using: &first) == options.shuffled(using: &second))
        #expect(options.randomElement(using: &first) == options.randomElement(using: &second))
    }

    /// The pool draws off the main thread, so a source must be able to go there.
    @Test func aSourceCanBeHandedToAnotherThread() {
        everySourceIsSendable(SteppingRandomSource.self)
    }
}
