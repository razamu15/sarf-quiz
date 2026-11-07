// A random source that gives the same numbers for the same seed, every run.

/// The same numbers for the same seed, every run, so a test or a preview draws
/// the same quiz each time.
///
///     var random = SeededRandomSource(seed: 7)
///     pool.draw(meeting: [], using: &random)      the same word on every run
///
/// It is SplitMix64: one number of state, stepped by a fixed odd constant and
/// mixed. The standard shuffle may still change between Swift versions, so a
/// test pins what a draw is, not which one it is.
///
/// Used by: the tests, the SwiftUI previews.
public struct SeededRandomSource: RandomSource {
    private var state: UInt64

    public init(seed: UInt64) {
        state = seed
    }

    public mutating func next() -> UInt64 {
        state &+= 0x9E37_79B9_7F4A_7C15
        var mixed = state
        mixed = (mixed ^ (mixed >> 30)) &* 0xBF58_476D_1CE4_E5B9
        mixed = (mixed ^ (mixed >> 27)) &* 0x94D0_49BB_1331_11EB
        return mixed ^ (mixed >> 31)
    }
}
