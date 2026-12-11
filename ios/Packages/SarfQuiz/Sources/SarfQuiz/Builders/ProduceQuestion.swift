// The write-the-word question: a chart cell described on the card, and the engine's own spelling the one answer.

import SarfCore

/// A write-the-word question about a word drawn from the pool. Nil only when
/// the draw finds none.
///
///     first-open pool   →   تَنْصُرُ, نصر I, present active marfūʿ, she
///
/// Used by: dispatch.
func produceQuestion(from pool: WordPool, using random: inout some RandomSource) -> Question? {
    guard let drawn = pool.draw(meeting: [], using: &random) else { return nil }
    return produceQuestion(about: drawn, in: pool)
}

/// A write-the-word question about this word: the root tiles, gloss and pills
/// on the card, and the engine's spelling the one answer.
///
///     تَنْصُرُ  →  .spec(gloss: "to help") · .typed(acceptedWord: "تَنْصُرُ")
///
/// The tiles and pills are read off the question's word spec, so the prompt
/// holds only the gloss.
///
/// Used by: produceQuestion(from:using:), its tests.
func produceQuestion(about drawn: DrawnWord, in pool: WordPool) -> Question {
    let spec = drawn.conjugationSpec
    // CHOICE: a word from a form its root isn't used in, or of a verb with no
    // citation, stops the app, because the maker always makes a question and an
    // empty meaning or a missing name would be a stand-in. The tests check that
    // every verb a word can be drawn from has a meaning that isn't blank and a citation.

    // A word is only drawn from a form its root is used in.
    guard let gloss = spec.root.forms[spec.form]?.quizMeaning else {
        preconditionFailure("\(spec.root.key) is not used in \(spec.form.name), so no word is drawn from it")
    }
    // FUTURE FIX, half a citation: a verb with a past but no present has no
    // citation, so it stops here; naming it by its past alone is SarfCore's call.
    guard let citation = pool.conjugation.citation(spec.root, form: spec.form) else {
        preconditionFailure("\(spec.root.key) in \(spec.form.name) has a word but no citation")
    }
    return Question(
        category: .produce,
        wordSpec: drawn.wordSpec,
        prompt: .spec(gloss: gloss),
        // The engine's own string is the one answer: the final ḥaraka is the
        // lesson, so "close" is not a pass.
        response: .typed(acceptedWord: drawn.word),
        feedback: Feedback(
            // A word with no English reading has none on the sheet, never an empty one.
            readings: MeaningService.verbMeaning(spec, slot: drawn.slot).map { [$0] } ?? [],
            word: drawn.word,
            citation: citation,
            facts: rootAndFormFacts(of: spec.root, in: spec.form, conjugation: pool.conjugation)
                + [FeedbackFact(verbMeaning: gloss)],
            notes: []))
}
