// The draw the three derived-noun questions share: verbs picked from the pool until one can carry the question.

import SarfCore

/// Verbs picked at random from the pool, up to 60, until one can carry the
/// question. Nil when none can.
///
///     derivedQuestionFromSomeVerb(in: pool, using: &random, asking: derivedPickQuestion(about:in:using:))
///       ولي I   nil: lafīf has no engine yet, so no nouns; another verb is picked
///       خرج X   Which is the doer noun (ism fāʿil) of this verb?   اِسْتَخْرَجَ
///
/// A derived noun has no chart and no pronoun slot, so it picks a verb, not a
/// chart cell, and each maker picks one of its nouns.
///
/// Used by: the three derived-noun entries, derivedPickQuestion(from:using:),
/// derivedKindQuestion(from:using:) and derivedFormQuestion(from:using:).
func derivedQuestionFromSomeVerb<Source: RandomSource>(
    in pool: WordPool, using random: inout Source,
    asking make: (RootInForm, WordPool, inout Source) -> Question?) -> Question? {
    for _ in 0..<60 {
        // A pool with no verbs has nothing to ask about.
        guard let verb = pool.candidates.randomElement(using: &random) else { return nil }
        if let question = make(verb, pool, &random) { return question }
    }
    return nil
}
