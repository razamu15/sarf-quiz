// Pick the derivative: a verb and the derived noun wanted, and the noun picked from up to four words.

import SarfCore

/// A pick-the-derivative question about some verb in the pool.
/// derivedKindQuestion(from:using:) and derivedFormQuestion(from:using:) are the
/// same, each with its own maker.
///
/// Used by: dispatch.
func derivedPickQuestion(from pool: WordPool, using random: inout some RandomSource) -> Question? {
    derivedQuestionFromSomeVerb(in: pool, using: &random, asking: derivedPickQuestion(about:in:using:))
}

/// Which of up to four words is this verb's N, the noun picked at random from the
/// kinds the plan ticks. The wrong words are the verb's other nouns of any kind, then the same noun from the root's
/// other forms, so each is a near miss. A verb with four other nouns shows three of them,
/// picked at random.
///
///     اِسْتَخْرَجَ "to extract", Form X, ism fāʿil
///       right مُسْتَخْرِج · wrong مُسْتَخْرَج, اِسْتِخْرَاج, and one of خَارِج, مُخَرِّج, …
///
/// Nil when the verb has fewer than two nouns of any kind, none of a kind the plan
/// ticks, or fewer than two wrong words.
///
/// Used by: derivedPickQuestion(from:using:), its tests.
func derivedPickQuestion(about verb: RootInForm, in pool: WordPool,
                         using random: inout some RandomSource) -> Question? {
    let nouns = pool.conjugation.derivedNouns(of: verb)
    // Fewer than two nouns of any kind and there is nothing to choose between.
    guard nouns.count >= 2 else { return nil }
    let askableNouns = pool.conjugation.derivedNouns(of: verb, among: pool.plan.derivedNounTypes)
    guard let noun = askableNouns.randomElement(using: &random) else { return nil }

    let mostWrong = ChoiceRule.derivedPick.wrongOptionRange.upperBound
    var nounsOfOtherTypes = nouns.filter { $0.derivedNounType != noun.derivedNounType }.map { other in
        AnswerOption(key: .word(other.word),
                     wordSpec: WordSpec(root: verb.root, form: verb.form,
                                        position: .derivedNoun(type: other.derivedNounType)),
                     isCorrect: false, governingParticle: nil)
    }
    // In order, the last of four would never be shown.
    if nounsOfOtherTypes.count > mostWrong { nounsOfOtherTypes = nounsOfOtherTypes.shuffled(using: &random) }
    let otherForms = VerbForm.allCases.filter { $0 != verb.form && verb.root.forms[$0] != nil }
        .shuffledFromTheEnd(using: &random)
    let sameNounInOtherForms = otherForms.compactMap { form in
        pool.conjugation.derivedNoun(verb.root, form: form, type: noun.derivedNounType).map { word in
            AnswerOption(key: .word(word),
                         wordSpec: WordSpec(root: verb.root, form: form,
                                            position: .derivedNoun(type: noun.derivedNounType)),
                         isCorrect: false, governingParticle: nil)
        }
    }
    // CHOICE: a word two nouns share is offered once, as the first of them: the
    // verb's own noun before another form's. The right word is never a wrong one.
    var offeredKeys: Set<OptionKey> = [.word(noun.word)]
    let wrongOptions = (nounsOfOtherTypes + sameNounInOtherForms)
        .filter { offeredKeys.insert($0.key).inserted }
        .prefix(mostWrong)
    guard wrongOptions.count >= ChoiceRule.derivedPick.wrongOptionRange.lowerBound else { return nil }

    let parts = DerivedQuestionParts(verb: verb, derivedNounType: noun.derivedNounType, in: pool)
    // CHOICE: a verb the pool offers with a name has its past he-form, since the
    // name is that and its present, so one without stops the app rather than
    // asking nothing. Only Form IX, which the pool leaves out, has a name and no chart.
    guard let pastHeForm = pool.conjugation.conjugate(
        ConjugationSpec(root: verb.root, form: verb.form, shape: .madiMalum), slot: .p3ms) else {
        preconditionFailure("\(verb.root.key) in \(verb.form.name) has a name but no past he-form")
    }
    let right = AnswerOption(key: .word(noun.word), wordSpec: parts.wordSpec, isCorrect: true, governingParticle: nil)
    return Question(
        category: .derivedPick,
        wordSpec: parts.wordSpec,
        prompt: .derivedRequest(verb: pastHeForm, gloss: parts.gloss),
        response: singleCorrect(right, among: Array(wrongOptions), using: &random),
        feedback: Feedback(
            readings: parts.readings,
            word: noun.word,
            citation: parts.citation,
            facts: parts.rootAndFormFacts + [FeedbackFact(derivedNounType: noun.derivedNounType)],
            notes: []))
}
