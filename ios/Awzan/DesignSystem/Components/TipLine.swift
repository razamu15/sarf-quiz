// One tip's line as the screens print it: the rule, and its Arabic example word by word.

/// A tip's words as a screen prints them: the English rule, then the Arabic example, its
/// words listed first to last.
///
///     rule              In Forms II, III and IV the prefix has a ḍamma in both voices. …
///     arabicExample     ["يُكْتِبُ", "يُكْتَبُ"]
///     arabicExample     ["يَكْتُبَانِ", "لَنْ يَكْتُبَا"]     a particle and its verb are one entry
///
/// Used by: QuizCopy.tipLine(_:), which words it; AnswerSheetTip and ResultsModel.Miss,
/// which carry it; TipLineText, which draws it.
public struct TipLine: Equatable, Sendable {
    /// The rule, English with Arabic inside it: `The ending ـتِ is أَنْتِ.`
    public let rule: String
    /// The example's entries, the first read first. Each is one word, or a particle with
    /// its verb. Nil when the tip has no example.
    public let arabicExample: [String]?

    public init(rule: String, arabicExample: [String]?) {
        precondition(arabicExample?.isEmpty != true, "an example has at least one word; a tip with none gives nil")
        self.rule = rule
        self.arabicExample = arabicExample
    }
}
