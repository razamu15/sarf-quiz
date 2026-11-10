// What the three derived-noun questions say alike about their noun: its word spec, its verb's gloss and its English.

import SarfCore

// CHOICE: the three makers read these from one place: their wording differs,
// but what they say about the noun doesn't.
/// What every derived-noun question says about the noun it asks about, whichever
/// question it is: which word it is, its verb's gloss, and its English.
///
///     خرج X, ism fāʿil      wordSpec خرج · X · ismFail · gloss "to extract" · readings ["one who extracts"]
///     مسس III, ism mafʿūl   readings []: a stative's ism mafʿūl has no English
///
/// Used by: derivedPickQuestion(about:in:using:), derivedKindQuestion(about:in:using:),
/// derivedFormQuestion(about:in:using:).
struct DerivedQuestionParts {
    /// The verb in its form, at the noun asked about.
    let wordSpec: WordSpec

    /// The verb's form's own gloss: "to extract".
    let gloss: String

    /// The noun's English, once, or none when it has no reading; never "".
    let readings: [String]

    init(verb: RootInForm, derivedNounType: DerivedNounType) {
        guard let rootForm = verb.root.forms[verb.form] else {
            preconditionFailure("\(verb.root.key) is not used in \(verb.form.name)")
        }
        wordSpec = WordSpec(root: verb.root, form: verb.form, position: .derivedNoun(type: derivedNounType))
        gloss = rootForm.gloss
        readings = MeaningService.derivedNounMeaning(verb.root, form: verb.form, type: derivedNounType)
            .map { [$0] } ?? []
    }
}
