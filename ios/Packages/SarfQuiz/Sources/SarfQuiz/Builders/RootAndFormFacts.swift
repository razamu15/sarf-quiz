// What every question's answer sheet says about the word's verb: its root, its form, and the root's Form I verb.

import SarfCore

/// The facts every question gives about its word's verb, in the order the sheet reads
/// them: the root, the form, and, for a word in Forms II to X whose root the lexicon
/// has in Form I, that Form I verb.
///
///     قدم, Form II     root قدم · Form II · Form I verb قَدُمَ يَقْدُمُ, to be old / ancient
///     نصر, Form I      root نصر · Form I
///     شرك, Form VIII   root شرك · Form VIII
///
/// Used by: the parse, from-meaning and write-the-word builders, and DerivedQuestionParts
/// for the three derived-noun builders.
func rootAndFormFacts(of root: Root, in form: VerbForm, conjugation: ConjugationService) -> [FeedbackFact] {
    var facts = [FeedbackFact(root: root), FeedbackFact(form: form)]
    switch form {
    case .i:
        // A Form I word's own verb is its Form I verb, so it gets no second one.
        return facts
    case .ii, .iii, .iv, .v, .vi, .vii, .viii, .ix, .x:
        // FUTURE FIX, a root with no Form I: the lexicon lists the forms that were
        // authored, and does not say a verb is unused in Form I (شرك has شَرِكَ in
        // Arabic and no Form I here). Such a root gets no fact and no sentence; the
        // sheet can say so only once the lexicon declares it.
        guard let formI = root.forms[.i] else { return facts }
        // Every verb in the lexicon has a citation: its past and present he-forms.
        guard let citation = conjugation.citation(root, form: .i) else {
            preconditionFailure("\(root.key) is in Form I but has no citation there")
        }
        facts.append(FeedbackFact(formIVerb: citation, meaning: formI.quizMeaning))
        return facts
    }
}
