// A conjugator that reads the corpus instead of building words.

/// Looks words up in the exported corpus, and answers nil for what the corpus
/// doesn't hold. `load` wires it to any group `engineBacking` puts on `.corpus`,
/// and the tests try it as any group's engine through `withEngine`.
///
/// The service has already checked that the word can exist, so a nil here means
/// the JS engine had no word either.
///
/// Used by: ConjugationService.load, and the tests through `withEngine`.
struct CorpusConjugator: VerbTypeConjugator {
    let corpus: GoldenCorpus

    func conjugate(_ spec: ConjugationSpec, slot: PronounSlot) -> String? {
        block(spec.root, spec.form)?.charts[spec.shape]?[slot]
    }

    func derivedNoun(root: Root, form: VerbForm, type: DerivedNounType) -> String? {
        block(root, form)?.derived[type]
    }

    /// The corpus names every form, Form IX included. The service only asks for
    /// the ones that have no chart to read a name from.
    func recognitionCitation(root: Root, form: VerbForm) -> String? {
        block(root, form)?.citation
    }

    /// The reference root is sālim, so it is never sent here: the sālim engine
    /// builds the patterns, and the corpus's pattern entries are only its oracle.
    private func block(_ root: Root, _ form: VerbForm) -> CorpusBlock? {
        corpus.roots[root.key]?[form]
    }

    /// The corpus was exported without this noun, so there is none to look up.
    func regularIsmZarf(root: Root, bab: Bab) -> String? { nil }
}
