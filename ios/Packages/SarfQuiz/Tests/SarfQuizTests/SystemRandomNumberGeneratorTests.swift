// The app's random source: the system's generator is one, and the standard shuffles take it.

import Testing
@testable import SarfQuiz

/// Compiles only for a RandomSource.
///
/// Used by: theSystemsGeneratorIsASource below.
private func requireRandomSource<Source: RandomSource>(_: Source.Type) {}

@Suite("The system's random source")
struct SystemRandomNumberGeneratorTests {
    @Test func theSystemsGeneratorIsASource() {
        requireRandomSource(SystemRandomNumberGenerator.self)
    }

    /// A shuffle with it keeps every option, and a pick is one of them.
    @Test func theStandardShufflesTakeIt() throws {
        let options = ["نَصَرَ", "نُصِرَ", "يَنْصُرُ", "يُنْصَرُ"]
        var random = SystemRandomNumberGenerator()
        #expect(options.shuffled(using: &random).sorted() == options.sorted())
        #expect(options.contains(try #require(options.randomElement(using: &random))))
    }
}
