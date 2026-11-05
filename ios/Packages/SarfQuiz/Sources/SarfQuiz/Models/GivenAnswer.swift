// What the student gave, as an answer keeps it: one case per response mode.

// CHOICE: one case per mode, so `divergeAt` exists only on a typed answer. The
// wanted keys are not saved: they are the question's right options.
/// What was given, kept with how it was judged. Its case is always its
/// question's response mode: grade() makes both.
///
///     choice   picked [word("تُنْصَرُ")]
///     typed    text يَنْصُرُ, divergeAt 3      the last letter's vowel is wrong
///     parse    form ✓ · tense ✓ · mood ✓ · voice ✓ · doer ✕
///
/// Used by: Answer, the answer sheets, the tips, Results' miss cards, the saved
/// answers' index.
public enum GivenAnswer: Hashable, Sendable, Codable {
    // CHOICE: a list in the order shown, never a Set, so one answer always saves
    // the same bytes.
    /// The keys picked, in the order the options were shown.
    case choice(picked: [OptionKey])

    /// What was typed, normalised to NFC and trimmed. `divergeAt` is the index of
    /// the first letter, with its marks, that differs from the accepted word. Nil
    /// when the two match.
    case typed(text: String, divergeAt: Int?)

    /// One judgement per row, in card order.
    case parse(rows: [AxisJudgement])
}
