// The derived nouns one verb makes, as a list in type order.

import SarfCore

// CHOICE: the list lives on the service, written from SarfQuiz, so the pool's
// walk and the derived-noun builders ask the one that knows which nouns exist.
extension ConjugationService {
    /// Every derived noun this verb makes, in type order. A noun the verb
    /// doesn't have is left out.
    ///
    ///     كتب, Form I   كَاتِب · مَكْتُوب · كِتَابَة
    ///     خرج, Form I   خَارِج · خُرُوج          (no object, so no ism mafʿūl)
    ///
    /// Used by: the pool's walk for the derived-noun quiz, the three derived-noun
    /// builders.
    func derivedNouns(of verb: RootInForm) -> [DerivedNoun] {
        DerivedNounType.allCases.compactMap { derivedNounType in
            derivedNoun(verb.root, form: verb.form, type: derivedNounType)
                .map { DerivedNoun(derivedNounType: derivedNounType, word: $0) }
        }
    }
}
