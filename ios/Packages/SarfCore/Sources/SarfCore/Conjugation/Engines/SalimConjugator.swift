// The engine for sound (sālim) verbs.

/// Builds the words of a sound root: a stem from its form and chart, an ending
/// from its slot, and for the present and the command a prefix on the front.
///
///     كتب, Form I (au), past, 3mp
///       stem    1 fatḥa 2 fatḥa 3        →  كَتَب
///       ending  ḍamma + وا               →  كَتَبُوا
///
/// ConjugationService has already checked that the word can exist. This answers
/// nil only when the sālim tables have no pattern for it: Form I without a bāb,
/// or a chart the form doesn't have.
///
/// Used by: ConjugationService, through `engines`.
struct SalimConjugator: VerbTypeConjugator {
    func conjugate(_ spec: ConjugationSpec, slot: PronounSlot) -> String? {
        let bab = spec.root.bab(for: spec.form)
        let stems = SalimGrammar.stems(for: spec.form)[spec.shape.stemChart]
        guard let stem = stems.resolve(bab: bab) else { return nil }
        let ending = SalimGrammar.ending(spec.shape.endingSet, slot)

        let joined = Templates.joinEnding(Templates.fill(stem, spec.root.radicals), ending)
        let word: String
        switch spec.tense {
        case .madi:
            word = joined
        case .mudari:
            // The letter is a fact about the pronoun, the ḥaraka one about the form
            // and voice.
            let letter = String(slot.mudariPrefixLetter)
            let haraka = String(spec.form.mudariPrefixHaraka[spec.voice].scalar)
            word = letter + haraka + joined
        case .amr:
            // The command drops the prefix, and props a hamza in its place where
            // the stem is left opening on a sukūn.
            word = Templates.amrOpening(form: spec.form, stem: stem, bab: bab) + joined
        }
        return Templates.norm(word)
    }

    func derivedNoun(root: Root, form: VerbForm, type: DerivedNounType) -> String? {
        SalimGrammar.nounStems(for: form)[type].map { Templates.norm(Templates.fill($0, root.radicals)) }
    }

    /// Form IX has no chart to read a name from, so its 3ms past and present are
    /// built from the stems, the way `conjugate` builds them: اِحْمَرَّ يَحْمَرُّ.
    ///
    /// Only this engine has these. A root that reaches it is sound, so the stems
    /// are right for it. The service asks only for a form that has no chart.
    func recognitionCitation(root: Root, form: VerbForm) -> String? {
        let madi = conjugate(ConjugationSpec(root: root, form: form, shape: .madiMalum), slot: .p3ms)
        let mudari = conjugate(ConjugationSpec(root: root, form: form, shape: .mudariMalumRaf), slot: .p3ms)
        guard let madi, let mudari else { return nil }
        return "\(madi) \(mudari)"
    }

    /// The ism ẓarf by this verb type's rule: مَكْتَب, مَجْلِس.
    ///
    /// Used by: ConjugationService.derivedNoun.
    func regularIsmZarf(root: Root, bab: Bab) -> String? {
        Templates.norm(Templates.fill(SalimGrammar.ismZarfStem(bab: bab), root.radicals))
    }
}
