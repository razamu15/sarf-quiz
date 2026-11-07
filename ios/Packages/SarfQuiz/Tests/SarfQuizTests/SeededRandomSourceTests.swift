// The seeded source: SplitMix64's own numbers, the same for the same seed, different for another.

import Testing
@testable import SarfQuiz

@Suite("The seeded random source")
struct SeededRandomSourceTests {
    /// The first numbers SplitMix64's reference gives for seeds 0 and 1234567.
    @Test func itGivesSplitMix64sNumbers() {
        var zero = SeededRandomSource(seed: 0)
        #expect(zero.next() == 0xE220_A839_7B1D_CDAF)
        #expect(zero.next() == 0x6E78_9E6A_A1B9_65F4)
        #expect(zero.next() == 0x06C4_5D18_8009_454F)

        var reference = SeededRandomSource(seed: 1_234_567)
        #expect((0..<5).map { _ in reference.next() } == [
            6_457_827_717_110_365_317, 3_203_168_211_198_807_973, 9_817_491_932_198_370_423,
            4_593_380_528_125_082_431, 16_408_922_859_458_223_821,
        ])
    }

    @Test func theSameSeedGivesTheSameNumbers() {
        var first = SeededRandomSource(seed: 7)
        var second = SeededRandomSource(seed: 7)
        #expect((0..<100).map { _ in first.next() } == (0..<100).map { _ in second.next() })
    }

    @Test func anotherSeedGivesOtherNumbers() {
        var seven = SeededRandomSource(seed: 7)
        var eight = SeededRandomSource(seed: 8)
        #expect((0..<10).map { _ in seven.next() } != (0..<10).map { _ in eight.next() })
    }

    /// The standard shuffle takes it as it is, and the same seed shuffles alike.
    @Test func theSameSeedShufflesAlike() {
        let slots = ["هُوَ", "هُمَا", "هُمْ", "هِيَ", "أَنْتَ", "أَنَا"]
        var first = SeededRandomSource(seed: 42)
        var second = SeededRandomSource(seed: 42)
        #expect(slots.shuffled(using: &first) == slots.shuffled(using: &second))
    }
}
