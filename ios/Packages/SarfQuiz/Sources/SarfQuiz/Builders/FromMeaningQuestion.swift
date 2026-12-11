// The match-the-meaning question: an English reading, and four words of one root to pick the one that says it.

import SarfCore

/// A match-the-meaning question about a word drawn from the pool. Nil when the
/// draw finds none, or the maker makes none.
///
/// Used by: dispatch.
func fromMeaningQuestion(from pool: WordPool, using random: inout some RandomSource) -> Question? {
    guard let drawn = pool.draw(meeting: [], using: &random) else { return nil }
    return fromMeaningQuestion(about: drawn, in: pool, using: &random)
}

/// Which of up to four words of this verb says this reading. Nil when the word
/// has no English reading, or 240 tries find fewer than two wrong options.
///
///     تُنْصَرَ   "she will not be helped"   →   لَنْ تُنْصَرَ ✓ · تُنْصَرُ · نُصِرَتْ · لَمْ تَنْصُرْ
///
/// Used by: fromMeaningQuestion(from:using:), its tests.
func fromMeaningQuestion(about drawn: DrawnWord, in pool: WordPool,
                         using random: inout some RandomSource) -> Question? {
    let spec = drawn.conjugationSpec
    guard let answerMeaning = MeaningService.verbMeaning(spec, slot: drawn.slot) else { return nil }

    let wrongOptionRange = ChoiceRule.fromMeaning.wrongOptionRange
    let forms = spec.root.recordedForms
    var seenWords: Set<String> = [drawn.word]
    var seenMeanings: Set<String> = [answerMeaning]
    var wrongOptions: [AnswerOption] = []

    // Each wrong option is another cell of the same root, kept only if its word
    // and its reading are both new.
    for _ in 0..<240 {
        guard wrongOptions.count < wrongOptionRange.upperBound else { break }
        // CHOICE: an empty list stops the app: a drawn word's root has its form,
        // and its pool has charts.
        guard let form = forms.randomElement(using: &random),
              let shape = pool.charts.randomElement(using: &random),
              let slot = shape.tense.slots.randomElement(using: &random)
        else { preconditionFailure("a meaning question needs a root with a form and a pool with a chart") }
        let other = ConjugationSpec(root: spec.root, form: form, shape: shape)
        guard let otherWord = pool.conjugation.conjugate(other, slot: slot), !seenWords.contains(otherWord)
        else { continue }
        // Both checks are needed: two words can share a reading, and two cells
        // can share a word (تَكْتُبُ for هِيَ and أَنْتَ).
        guard let meaning = MeaningService.verbMeaning(other, slot: slot), !seenMeanings.contains(meaning)
        else { continue }
        seenWords.insert(otherWord)
        seenMeanings.insert(meaning)
        wrongOptions.append(AnswerOption(
            key: .word(otherWord),
            wordSpec: WordSpec(root: spec.root, form: form, position: .chartCell(shape: shape, slot: slot)),
            isCorrect: false,
            governingParticle: MeaningService.governingParticle(for: other, preferring: nil)?.arabic))
    }
    guard wrongOptions.count >= wrongOptionRange.lowerBound else { return nil }

    let rightOption = AnswerOption(
        key: .word(drawn.word),
        wordSpec: drawn.wordSpec,
        isCorrect: true,
        governingParticle: MeaningService.governingParticle(for: spec, preferring: nil)?.arabic)

    guard let citation = pool.conjugation.citation(spec.root, form: spec.form) else {
        preconditionFailure("\(spec.root.key) in \(spec.form.name) has a word but no citation")
    }
    // A governed muḍāriʿ is named through its particle, so the sheet shows
    // why the ending is what it is.
    // CHOICE: the particle that forces the mood, behind the marfūʿ check, though
    // no particle forces the marfūʿ.
    let particle: GoverningParticle? = if let mood = spec.mood, mood != .raf {
        MeaningService.particle(forcing: mood)
    } else {
        nil
    }
    // CHOICE: the tense, voice, mood and pronoun are the glossary's own, so
    // maʿlūm reads مَعْرُوف, as every chip does.
    var facts = rootAndFormFacts(of: spec.root, in: spec.form, conjugation: pool.conjugation)
    facts += [FeedbackFact(tense: spec.tense), FeedbackFact(voice: spec.voice)]
    if let mood = spec.mood {
        facts.append(FeedbackFact(irabState: IrabState(mood)))
    }
    facts.append(FeedbackFact(doer: drawn.slot))
    var notes: [String] = []
    if let particle {
        let phrase = MeaningService.verbPhrase(spec, word: drawn.word)
        notes.append("As in \(phrase) — \(particle.arabic) \(particle.effect).")
    }

    return Question(
        category: .fromMeaning,
        wordSpec: drawn.wordSpec,
        prompt: .meaning(reading: answerMeaning),
        response: singleCorrect(rightOption, among: wrongOptions, using: &random),
        feedback: Feedback(readings: [answerMeaning], word: drawn.word, citation: citation,
                           facts: facts, notes: notes))
}
