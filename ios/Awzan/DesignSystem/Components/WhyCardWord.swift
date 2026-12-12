// One word in a column of an Explain card, with the particle before it and the letters to colour.

/// A word as an Explain card's column draws it: the letters that differ from the other
/// column's word, a letter with its ḥarakāt, counted from 0, and the particle before
/// it, which is never coloured.
///
///     يُكْتَبُ [0, 2]      لَنْ يَكْتُبَ [3]
///
/// Used by: WhyCardWords and WhyCardPickedWord, which hold them; WhySideBySide, which
/// draws them.
public struct WhyCardWord: Equatable, Sendable {
    /// `لَنْ`; nil when the word stands alone.
    public let particle: String?
    public let word: String
    /// The letters of `word` to colour; the particle is not counted.
    public let differingLetters: Set<Int>

    public init(particle: String?, word: String, differingLetters: Set<Int>) {
        self.particle = particle
        self.word = word
        self.differingLetters = differingLetters
    }
}
