// What the three derived-noun questions say alike about their noun: its word spec, its verb's gloss and name, its English.

import SarfCore

// CHOICE: the three makers read these from one place: their wording differs,
// but what they say about the noun doesn't.
/// What every derived-noun question says about the noun it asks about, whichever
/// question it is: which word it is, its verb's gloss and name, its English, and the
/// facts about its verb.
///
///     خرج X, ism fāʿil      wordSpec خرج · X · ismFail · gloss "to extract"
///                           citation اِسْتَخْرَجَ يَسْتَخْرِجُ · readings ["one who extracts"]
///     مسس III, ism mafʿūl   readings []: a stative's ism mafʿūl has no English
///
/// A verb with nouns and no name stops the app: a Form I with no bāb would be
/// one, and no root has that today.
///
/// Used by: derivedPickQuestion(about:in:using:), derivedKindQuestion(about:in:using:),
/// derivedFormQuestion(about:in:using:).
struct DerivedQuestionParts {
    /// The verb in its form, at the noun asked about.
    let wordSpec: WordSpec

    /// The meaning the quiz asks of the verb's form: "to extract".
    let gloss: String

    /// The verb's name, its past and present he-forms: اِسْتَخْرَجَ يَسْتَخْرِجُ.
    let citation: String

    /// The noun's English, once, or none when it has no reading; never "".
    let readings: [String]

    /// The sheet's facts about the verb: its root, its form, and its root's Form I verb
    /// when the form is another and the lexicon has one.
    let rootAndFormFacts: [FeedbackFact]

    init(verb: RootInForm, derivedNounType: DerivedNounType, in pool: WordPool) {
        guard let rootForm = verb.root.forms[verb.form] else {
            preconditionFailure("\(verb.root.key) is not used in \(verb.form.name)")
        }
        guard let citation = pool.conjugation.citation(verb.root, form: verb.form) else {
            preconditionFailure("\(verb.root.key) in \(verb.form.name) has nouns but no name")
        }
        wordSpec = WordSpec(root: verb.root, form: verb.form, position: .derivedNoun(type: derivedNounType))
        gloss = rootForm.quizMeaning
        self.citation = citation
        readings = MeaningService.derivedNounMeaning(verb.root, form: verb.form, type: derivedNounType)
            .map { [$0] } ?? []
        rootAndFormFacts = SarfQuiz.rootAndFormFacts(of: verb.root, in: verb.form, conjugation: pool.conjugation)
    }
}
