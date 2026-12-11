// What every question's answer sheet says about the word's verb: its root and its form.

import SarfCore

/// The facts every question gives about its word's verb, in the order the sheet reads
/// them: the root, then the form.
///
///     قدم, Form II     root قدم · Form II
///     نصر, Form I      root نصر · Form I
///
/// Used by: the parse, from-meaning and write-the-word builders, and DerivedQuestionParts
/// for the three derived-noun builders.
func rootAndFormFacts(of root: Root, in form: VerbForm) -> [FeedbackFact] {
    [FeedbackFact(root: root), FeedbackFact(form: form)]
}
