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
    /// Used by: derivedNouns(of:among:), the three derived-noun builders (for the
    /// wrong options and the right answers, which may be of any kind).
    func derivedNouns(of verb: RootInForm) -> [DerivedNoun] {
        DerivedNounType.allCases.compactMap { derivedNounType in
            derivedNoun(verb.root, form: verb.form, type: derivedNounType)
                .map { DerivedNoun(derivedNounType: derivedNounType, word: $0) }
        }
    }

    /// The nouns of this verb that a plan asks about: those of the kinds it ticks.
    ///
    ///     خرج, Form I, ismFail ticked   خَارِج
    ///     خرج, Form I, nothing ticked   (none)
    ///
    /// Used by: the pool's walk for the derived-noun quiz (what it counts), the three
    /// derived-noun builders (which noun they ask about).
    func derivedNouns(of verb: RootInForm, among derivedNounTypes: Set<DerivedNounType>) -> [DerivedNoun] {
        derivedNouns(of: verb).filter { derivedNounTypes.contains($0.derivedNounType) }
    }
}
