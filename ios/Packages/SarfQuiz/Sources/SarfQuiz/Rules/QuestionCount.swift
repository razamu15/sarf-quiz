// How many questions a pool can give, in the unit the setup bar names.

// CHOICE: the count carries its unit, so the setup bar never works out from the
// quiz type whether to say words or questions.
/// How many different questions a pool can give. A parse session counts words,
/// one card each, whatever its rows. The others count each word once per live
/// kind.
///
///     parse, default plan       words(1400)        "≈ 1,400 words"
///     derived nouns, same verbs questions(423)     141 nouns × 3 kinds
///
/// Used by: the setup bar (the count, and Start, disabled at zero).
public enum QuestionCount: Hashable, Sendable {
    case words(Int)
    case questions(Int)
}
