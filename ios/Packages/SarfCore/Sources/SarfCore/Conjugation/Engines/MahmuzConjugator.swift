// The engine for mahmūz verbs, whose one irregular radical is a hamza.

/// Builds the words of a mahmūz root the way the sālim engine does, then seats
/// each hamza on its carrier. Only the finished word knows what stands on either
/// side of the hamza, so the seating runs last.
///
///     أخذ, Form I (au), present, 1s
///       built   أَ + ءْخُذُ    →   أَءْخُذُ
///       seated                  →   آخُذُ
///
/// ConjugationService has already checked that the word can exist. This answers
/// nil when the mahmūz tables have no pattern for it: Form I without a bāb, a
/// chart the form doesn't have, or a form the tables don't write (اِتَّخَذَ).
///
/// Used by: ConjugationService, through `engines`.
struct MahmuzConjugator: VerbTypeConjugator {
    func conjugate(_ spec: ConjugationSpec, slot: PronounSlot) -> String? {
        // The engine's own nil, not a service check: whether a verb type has a
        // pattern for a form is the engine's business.
        if MahmuzGrammar.unwrittenForms[spec.root.key]?.contains(spec.form) == true { return nil }

        let bab = spec.root.bab(for: spec.form)
        let stems = MahmuzGrammar.stems(for: spec.form)[spec.shape.stemChart]
        guard let regular = stems.resolve(bab: bab) else { return nil }
        // خُذْ، كُلْ، مُرْ: the Form I command of these three has no fāʾ, so `amrOpening` finds no sukūn to prop.
        let dropsFaa = spec.form == .i && spec.tense == .amr && MahmuzGrammar.amrDropsFaa.contains(spec.root.key)
        let stem = dropsFaa ? Self.strikingTheSakinFaa(from: regular) : regular
        let ending = MahmuzGrammar.ending(spec.shape.endingSet, slot)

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
        return Templates.norm(HamzaSeating.seatHamzas(word))
    }

    /// The same templates as sālim's, with the same seating pass: قَارِئ, مَقْرُوء,
    /// آخِذ and مُؤَكِّل.
    ///
    /// Used by: ConjugationService, through `engines`.
    func derivedNoun(root: Root, form: VerbForm, type: DerivedNounType) -> String? {
        if MahmuzGrammar.unwrittenForms[root.key]?.contains(form) == true { return nil }
        return MahmuzGrammar.nounStems(for: form)[type].map {
            Templates.norm(HamzaSeating.seatHamzas(Templates.fill($0, root.radicals)))
        }
    }

    /// The stem with its first "1 sukūn" taken out, so the ʿayn keeps the vowel
    /// the bāb gave it:
    ///
    ///     1ْ2ُ3 (يَأْخُذُ)   →   2ُ3 (خُذْ)
    ///
    /// Read as scalars: a `Character` holds the 1 and its sukūn together.
    ///
    /// Used by: conjugate, for the command of the verbs in `amrDropsFaa`.
    private static func strikingTheSakinFaa(from stem: String) -> String {
        let scalars = Array(stem.unicodeScalars)
        guard let start = scalars.indices.dropLast().first(where: { scalars[$0] == "1" && scalars[$0 + 1] == Mark.sukun })
        else { return stem }
        var kept = String.UnicodeScalarView()
        kept.append(contentsOf: scalars[..<start])
        kept.append(contentsOf: scalars[(start + 2)...])
        return String(kept)
    }

    /// The ism ẓarf by this verb type's rule: مَأْخَذ, مَلْجَأ.
    ///
    /// Used by: ConjugationService.derivedNoun.
    func regularIsmZarf(root: Root, bab: Bab) -> String? {
        Templates.norm(HamzaSeating.seatHamzas(Templates.fill(MahmuzGrammar.ismZarfStem(bab: bab), root.radicals)))
    }
}
