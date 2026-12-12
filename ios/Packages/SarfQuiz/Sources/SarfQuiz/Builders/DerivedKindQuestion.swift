// Which derivative it is: a derived noun shown, and which of the noun types it is.

import SarfCore

/// A which-derivative question about some verb in the pool.
///
/// Used by: dispatch.
func derivedKindQuestion(from pool: WordPool, using random: inout some RandomSource) -> Question? {
    derivedQuestionFromSomeVerb(in: pool, using: &random, asking: derivedKindQuestion(about:in:using:))
}

/// Which noun type one of this verb's nouns is, the noun picked at random from the
/// kinds the plan ticks. The options are the noun types made in the verb's form: five in
/// Form I, three in the rest. Each one the verb spells as this noun is right, and one pick
/// answers it.
///
///     مُسْتَخْرِج "to extract"   →   ism fāʿil ✓ · ism mafʿūl · maṣdar
///     مُشْتَقّ "to derive"       →   ism fāʿil ✓ · ism mafʿūl ✓ · maṣdar
///     مَبِيع "to sell"           →   ism fāʿil · ism mafʿūl ✓ · maṣdar · ism ẓarf ✓ · ism āla
///
/// Nil when the verb has no noun of a kind the plan ticks.
///
/// Used by: derivedKindQuestion(from:using:), its tests.
func derivedKindQuestion(about verb: RootInForm, in pool: WordPool,
                         using random: inout some RandomSource) -> Question? {
    let nouns = pool.conjugation.derivedNouns(of: verb)
    // The noun asked about is of a kind the plan ticks; the right answers may be of any kind.
    let askableNouns = pool.conjugation.derivedNouns(of: verb, among: pool.plan.derivedNounTypes)
    guard let noun = askableNouns.randomElement(using: &random) else { return nil }

    // Two noun types spelt alike are both right: مُشْتَقّ is the ism fāʿil and the
    // ism mafʿūl of اِشْتَقَّ.
    let rightNounTypes = nouns.filter { $0.word == noun.word }.map(\.derivedNounType)
    let parts = DerivedQuestionParts(verb: verb, derivedNounType: noun.derivedNounType, in: pool)
    // CHOICE: the options are made here, not by singleCorrect, which takes one
    // right option. The noun's own type first, then every other one made in this
    // form, even one this verb has no noun of.
    let otherTypes = DerivedNounType.allCases.filter { $0 != noun.derivedNounType && $0.isMade(in: verb.form) }
    let options = ([noun.derivedNounType] + otherTypes)
        .map { nounType in
            AnswerOption(key: .derivedNounType(nounType), wordSpec: nil,
                         isCorrect: rightNounTypes.contains(nounType), governingParticle: nil)
        }
    let wrongOptionCount = options.count { !$0.isCorrect }
    // CHOICE: every wrong noun type is offered, not cut to the row's most, so a
    // count outside ChoiceRule.derivedKind's range stops the app instead.
    precondition(ChoiceRule.derivedKind.wrongOptionRange.contains(wrongOptionCount),
                 "\(wrongOptionCount) wrong noun types, outside ChoiceRule.derivedKind's range")
    return Question(
        category: .derivedKind,
        wordSpec: parts.wordSpec,
        prompt: .derivedWord(text: noun.word, gloss: parts.gloss),
        response: .choice(selectionRule: ChoiceRule.derivedKind.selectionRule,
                          options: options.shuffled(using: &random)),
        feedback: Feedback(
            readings: parts.readings,
            word: noun.word,
            citation: parts.citation,
            // Every right noun type is a fact: مُشْتَقّ is two.
            facts: parts.rootAndFormFacts + rightNounTypes.map { FeedbackFact(derivedNounType: $0) },
            notes: []))
}
