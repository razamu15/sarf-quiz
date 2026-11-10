// A random source for tests that hands out recorded numbers, in order, each read as the prototype read it.

@testable import SarfQuiz

// CHOICE: one source for every test that replays numbers, in its own file.
// FUTURE FIX, one replaying source: FromMeaningQuestionParityTests keeps a
// private copy of this, JSRandomNumbers. It should use this one.
/// Recorded random numbers, handed out in the order they were used. Each is a
/// whole number below 2^32 that the prototype read as a fraction of 2^32. Moved
/// to the top of a UInt64, it makes `randomElement` and `Int.random(in:)` pick
/// the index the prototype picked; an odd one never makes them draw again.
///
///     var random = ReplayedRandomNumbers([0x8000_0001])     ½
///     ["a", "b"].randomElement(using: &random)             "b"
///
/// Used by: DerivedQuestionParityTests, handing each maker and entry the JS's
/// numbers; DerivedQuestionSmokeTests, for the order a maker draws in;
/// ShuffledFromTheEndTests.
struct ReplayedRandomNumbers: RandomSource {
    let numbers: [UInt32]

    /// How many have been handed out.
    private(set) var used = 0

    /// Set when more were asked for than were recorded.
    private(set) var ranOut = false

    init(_ numbers: [UInt32]) {
        self.numbers = numbers
    }

    mutating func next() -> UInt64 {
        guard used < numbers.count else {
            ranOut = true
            return 1
        }
        defer { used += 1 }
        return UInt64(numbers[used]) << 32
    }
}
