// Which form it is from: a derived noun shown, and which form of its root it is made in.

import SarfCore

/// A which-form question about some verb in the pool.
///
/// Used by: dispatch.
func derivedFormQuestion(from pool: WordPool, using random: inout some RandomSource) -> Question? {
    derivedQuestionFromSomeVerb(in: pool, using: &random, asking: derivedFormQuestion(about:in:using:))
}

/// Which form one of this verb's nouns is from, the noun picked at random. A
/// wrong form is one that would write a different noun of its type from the
/// same root, whether or not the root is used in it. Form IX is never offered.
///
///     نَاصِر "to help", Form I   →   I ✓ · three of II مُنَصِّر, III مُنَاصِر, IV مُنْصِر, …
///
/// Nil when the verb has no noun of a kind the plan ticks, or fewer than two other forms write a
/// different noun of its type.
///
/// Used by: derivedFormQuestion(from:using:), its tests.
func derivedFormQuestion(about verb: RootInForm, in pool: WordPool,
                         using random: inout some RandomSource) -> Question? {
    // The noun asked about is of a kind the plan ticks.
    let askableNouns = pool.conjugation.derivedNouns(of: verb, among: pool.plan.derivedNounTypes)
    guard let noun = askableNouns.randomElement(using: &random) else { return nil }

    // A wrong form must write a different word for this noun type, or the
    // question has two right answers.
    let wrongForms = VerbForm.allCases.filter { $0 != verb.form && pool.conjugation.conjugates($0) }
        .shuffledFromTheEnd(using: &random)
        .filter { form in
            guard let word = pool.conjugation.derivedNoun(verb.root, asIfInForm: form,
                                                          type: noun.derivedNounType) else { return false }
            return word != noun.word
        }
        .prefix(ChoiceRule.derivedForm.wrongOptionRange.upperBound)
    guard wrongForms.count >= ChoiceRule.derivedForm.wrongOptionRange.lowerBound else { return nil }

    let parts = DerivedQuestionParts(verb: verb, derivedNounType: noun.derivedNounType, in: pool)
    let right = AnswerOption(key: .form(verb.form), wordSpec: nil, isCorrect: true, governingParticle: nil)
    let wrongOptions = wrongForms.map { form in
        AnswerOption(key: .form(form), wordSpec: nil, isCorrect: false, governingParticle: nil)
    }
    return Question(
        category: .derivedForm,
        wordSpec: parts.wordSpec,
        prompt: .derivedWord(text: noun.word, gloss: parts.gloss),
        response: singleCorrect(right, among: wrongOptions, using: &random),
        feedback: Feedback(
            readings: parts.readings,
            word: noun.word,
            citation: parts.citation,
            facts: parts.rootAndFormFacts + [FeedbackFact(derivedNounType: noun.derivedNounType)],
            notes: []))
}
