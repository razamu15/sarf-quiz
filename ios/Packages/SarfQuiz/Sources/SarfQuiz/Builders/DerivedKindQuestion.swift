// Which derivative it is: a derived noun shown, and which of the three noun types it is.

import SarfCore

/// A which-derivative question about some verb in the pool.
///
/// Used by: dispatch.
func derivedKindQuestion(from pool: WordPool, using random: inout some RandomSource) -> Question? {
    derivedQuestionFromSomeVerb(in: pool, using: &random, asking: derivedKindQuestion(about:in:using:))
}

/// Which noun type one of this verb's nouns is, the noun picked at random. The
/// options are the three noun types.
///
///     مُسْتَخْرِج "to extract"   →   ism fāʿil ✓ · ism mafʿūl · maṣdar
///
/// Nil when the verb has none.
///
/// Used by: derivedKindQuestion(from:using:), its tests.
func derivedKindQuestion(about verb: RootInForm, in pool: WordPool,
                         using random: inout some RandomSource) -> Question? {
    let nouns = pool.conjugation.derivedNouns(of: verb)
    guard let noun = nouns.randomElement(using: &random) else { return nil }

    let parts = DerivedQuestionParts(verb: verb, derivedNounType: noun.derivedNounType, in: pool)
    let right = AnswerOption(key: .derivedNounType(noun.derivedNounType), wordSpec: nil,
                             isCorrect: true, governingParticle: nil)
    // Every other noun type, even one this verb has no noun of.
    let wrongOptions = DerivedNounType.allCases.filter { $0 != noun.derivedNounType }.map { other in
        AnswerOption(key: .derivedNounType(other), wordSpec: nil, isCorrect: false, governingParticle: nil)
    }
    // CHOICE: every other noun type is offered, not cut to the row's most, so a
    // count outside ChoiceRule.derivedKind's range stops the app instead.
    precondition(ChoiceRule.derivedKind.wrongOptionRange.contains(wrongOptions.count),
                 "\(wrongOptions.count) other noun types, outside ChoiceRule.derivedKind's range")
    return Question(
        category: .derivedKind,
        wordSpec: parts.wordSpec,
        prompt: .derivedWord(text: noun.word, gloss: parts.gloss),
        response: singleCorrect(right, among: wrongOptions, using: &random),
        feedback: Feedback(
            readings: parts.readings,
            // CHOICE: the same sentence as derivedPickQuestion(about:in:using:)'s,
            // written in each builder's file.
            explanation: "\(noun.word) is the \(noun.derivedNounType.term.arabic) of \(parts.citation)."))
}
