// One tip: the rule behind a wrong answer, in a sentence or two, with its Arabic example.

/// A rule the answer sheet shows under a missed row.
///
///     voice-prefix-damma   "A ḍamma on the prefix means majhūl. Any other vowel means maʿrūf."   يُكْتَبُ · يَكْتُبُ
///
/// A tip is about the mistake, never the word: the sheet's facts already say
/// what is true of this word.
///
/// Used by: Tip.forEachMissedRow(of:) and Tip.answering(_:in:); every screen that shows a tip.
public struct Tip: Hashable, Sendable, Decodable {
    /// The tip's name, unique in the book: `voice-prefix-damma`.
    public let id: String

    /// The rule, the same sentence for every word it follows.
    public let english: String

    /// The Arabic example printed after the rule. Nil when the tip has none.
    public let arabicExample: String?
}
