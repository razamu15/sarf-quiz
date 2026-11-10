// A shuffle from the last position down, whose order is pinned by the numbers it is handed.

// CHOICE: a shuffle of its own, not the standard shuffled(using:), which walks
// from the front and may change between Swift versions. This one's order is
// pinned by its numbers, so recorded numbers always pick the same options.
extension Array {
    /// The elements in a random order: each position, from the last down to the
    /// second, swaps with a random position at or before it. It asks for one
    /// number fewer than it has elements.
    ///
    ///     [I, II, III, IV, V], handed ½, ¼, ¾, ¹⁄₁₆   →   [IV, I, V, II, III]
    ///
    /// Used by: derivedPickQuestion(about:in:using:), for the root's other forms;
    /// derivedFormQuestion(about:in:using:), for the wrong forms; ShuffledFromTheEndTests.
    func shuffledFromTheEnd(using random: inout some RandomSource) -> [Element] {
        var shuffled = self
        for position in shuffled.indices.dropFirst().reversed() {
            shuffled.swapAt(position, Int.random(in: 0...position, using: &random))
        }
        return shuffled
    }
}
