// One recognition tip: the rule behind a wrong answer, in a sentence or two, with its Arabic example.

/// A rule the answer sheet shows under a missed row, written once and named.
///
///     voice-prefix-damma   "A ḍamma on the prefix means majhūl. Any other vowel means maʿrūf."   يُكْتَبُ · يَكْتُبُ
///
/// A tip is about the mistake, never the word: the sheet's facts already say
/// what is true of this word, and the tip says the rule behind the miss. Where
/// it applies is written in its row's grids, not on the tip.
///
/// Used by: the row tables under Tables/ (each names its tips), Tip.forEachMissedRow(of:)
/// and Tip.answering(_:in:) (what the screens show), the old trigger table (TriggeredTip).
public struct Tip: Hashable, Sendable {
    // CHOICE: a name in a string, not an enum of every tip: nothing saves it, and
    // each row's file is the one list of its tips.
    /// The tip's name, unique across every row: `voice-prefix-damma`.
    public let id: String

    /// The rule, the same sentence for every word it follows.
    public let english: String

    /// The Arabic example printed after the rule. Nil when the tip has none.
    public let arabicExample: String?

    // CHOICE: internal, so only SarfQuiz writes a tip and a screen reads only its text.
    init(id: String, english: String, arabicExample: String?) {
        self.id = id
        self.english = english
        self.arabicExample = arabicExample
    }
}
