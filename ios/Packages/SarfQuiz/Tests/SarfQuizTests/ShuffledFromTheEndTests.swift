// The shuffle the derived-noun builders use: from the last position down, its order fixed by its numbers.

import SarfCore
import Testing
@testable import SarfQuiz

@Suite("A shuffle from the end")
struct ShuffledFromTheEndTests {
    /// Handed ½, ¼, ¾ and ¹⁄₁₆, five forms come out as question.js's shuffle
    /// orders them with the same numbers: IV, I, V, II, III.
    @Test func itGivesThePrototypesOrder() {
        var random = ReplayedRandomNumbers([0x8000_0001, 0x4000_0001, 0xC000_0001, 0x1000_0001])
        let forms: [VerbForm] = [.i, .ii, .iii, .iv, .v]
        #expect(forms.shuffledFromTheEnd(using: &random) == [.iv, .i, .v, .ii, .iii])
        #expect(random.used == 4 && !random.ranOut)
    }

    /// It asks for one number fewer than it has elements, none for one or none,
    /// and gives back the same elements.
    @Test func itAsksForOneNumberFewerThanItHasElements() {
        for count in 0...10 {
            var random = ReplayedRandomNumbers(Array(repeating: 0x9E37_79B9, count: 10))
            let shuffled = Array(0..<count).shuffledFromTheEnd(using: &random)
            #expect(random.used == max(count - 1, 0), "\(count) elements")
            #expect(shuffled.sorted() == Array(0..<count), "\(count) elements")
        }
    }

    /// Over 200 seeds, three elements come out in each of their six orders.
    @Test func everyOrderComesOut() {
        let orders = Set((0..<200 as Range<UInt64>).map { seed in
            var random = SeededRandomSource(seed: seed)
            return ["a", "b", "c"].shuffledFromTheEnd(using: &random)
        })
        #expect(orders.count == 6)
    }
}
