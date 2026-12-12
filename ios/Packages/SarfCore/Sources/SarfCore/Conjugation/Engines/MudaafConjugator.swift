// The engine for doubled (muḍāʿaf) verbs.

/// Builds the words of a doubled root the way the sālim engine does, except
/// that the stem depends on the slot: the ʿayn and the lām merge where the
/// ending leaves the lām a ḥaraka, and come apart where it puts a sukūn on it.
///
///     مدد, Form I, past, 3ms   sakin        stem 1 fatḥa 2 shadda     →  مَدَّ
///     مدد, Form I, past, 1s    mutaharrik   stem 1 fatḥa 2 fatḥa 3    →  مَدَدْتُ
///
/// ConjugationService has already checked that the word can exist. This answers
/// nil only when the muḍāʿaf tables have no pattern for it: Form I's maʿlūm
/// present or command without a bāb, or a chart the form doesn't have.
///
/// Used by: ConjugationService, through `engines`.
struct MudaafConjugator: VerbTypeConjugator {
    /// One word: the slot's stem, its ending, and the prefix or the command's
    /// opening.
    ///
    /// Used by: ConjugationService.conjugate, and conjugateTable for a whole chart.
    func conjugate(_ spec: ConjugationSpec, slot: PronounSlot) -> String? {
        guard let stem = stem(for: spec, slot: slot) else { return nil }
        // The form's own ending where it has one, else the verb type's.
        let set = spec.shape.endingSet
        let ending = MudaafGrammar.formEnding(spec.form, set, slot) ?? MudaafGrammar.ending(set, slot)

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
            // the stem is left opening on a sukūn: مُدَّ, but اُمْدُدْنَ.
            let bab = spec.root.bab(for: spec.form)
            word = Templates.amrOpening(form: spec.form, stem: stem, bab: bab) + joined
        }
        return Templates.norm(word)
    }

    /// The stem template one slot takes in the spec's chart, or nil when the
    /// tables have none.
    ///
    ///     مدد, Form I, past, 3ms   →   1 fatḥa 2 shadda
    ///     مدد, Form I, past, 1s    →   1 fatḥa 2 fatḥa 3
    ///
    /// CHOICE: its own method, not inline in conjugate, so the stem checks ask
    /// for the stem the word is built on rather than read the table.
    ///
    /// Used by: conjugate, and the stem checks in MudaafEngineTests.
    func stem(for spec: ConjugationSpec, slot: PronounSlot) -> String? {
        switch MudaafGrammar.stems(for: spec.form)[spec.shape.stemChart] {
        // Forms II and V never merge, so one template serves every slot.
        case .template(let template):
            return template
        // Form I's maʿlūm present, which the command reads too. The bāb is never
        // guessed: without one there is no stem.
        case .perBab(let stems):
            guard let bab = spec.root.bab(for: spec.form), let babStems = stems[bab] else { return nil }
            return babStems[slot.mudariEndingClass]
        // Every other chart is split by the slot's ending class alone.
        case .madi(let stems):
            return stems[slot.madiEndingClass]
        case .mudari(let stems):
            return stems[slot.mudariEndingClass]
        case .noChart:
            return nil
        }
    }

    /// The form's noun template filled with the root: مَادّ, مُسْتَمِدّ.
    ///
    /// Used by: ConjugationService.derivedNoun.
    func derivedNoun(root: Root, form: VerbForm, type: DerivedNounType) -> String? {
        MudaafGrammar.nounStems(for: form)[type].map { Templates.norm(Templates.fill($0, root.radicals)) }
    }

    /// The ism ẓarf by this verb type's rule: مَمَرّ, مَحِلّ.
    ///
    /// Used by: ConjugationService.derivedNoun.
    func regularIsmZarf(root: Root, bab: Bab) -> String? {
        Templates.norm(Templates.fill(MudaafGrammar.ismZarfStem(bab: bab), root.radicals))
    }
}
