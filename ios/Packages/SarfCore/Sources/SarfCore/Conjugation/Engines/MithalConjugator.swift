// The engine for mithāl verbs, whose fāʾ is و or ي.

/// Builds the words of a mithāl root the way the sālim engine does, from stems
/// that write the fāʾ as the ḥaraka in front of it asks. Then it takes the sukūn
/// off every long vowel and seats any hamza.
///
///     وعد, Form I (ai), present, 3ms
///       stem    2 kasra 3          →  عِد      (a kasra on the ʿayn: the wāw drops)
///       prefix  يَـ, ending ḍamma   →  يَعِدُ
///
/// ConjugationService has already checked that the word can exist. This answers
/// nil only when the mithāl tables have no pattern for it: Form I maʿlūm without a
/// bāb, a wāwī bāb ia root that doesn't say whether its wāw drops, a chart the
/// form doesn't have, or Form IX.
///
/// Used by: ConjugationService (through `engines`), and the mithāl tests through
/// `withEngine`.
struct MithalConjugator: VerbTypeConjugator {
    /// One word: the stem, its ending, the prefix or the command's opening, then
    /// the long vowels unmarked and the hamzas seated.
    ///
    /// Used by: ConjugationService.conjugate, and conjugateTable for a whole chart.
    func conjugate(_ spec: ConjugationSpec, slot: PronounSlot) -> String? {
        let bab = spec.root.bab(for: spec.form)
        guard let stem = stem(spec, bab: bab) else { return nil }
        let ending = MithalGrammar.ending(spec.shape.endingSet, slot)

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
            // The opening and the fāʾ's letter are one decision: see `openingTheCommand`.
            word = Self.openingTheCommand(joined, form: spec.form, bab: bab, faa: spec.root.radicals.fa)
        }
        // On the whole word, since the ḥaraka in front of a sākin و or ي, from the
        // template, the prefix or the opening, decides whether it is a long vowel:
        // يَيْقَنُ keeps its sukūn, اِيقَنْ and أُوعِدَ don't.
        return HamzaSeating.seatHamzas(Templates.unmarkMaddLetters(Templates.norm(word)))
    }

    /// The stem template of one word, or nil when the tables have none.
    ///
    ///     وعد, Form I (ai), present maʿlūm   →   2 kasra 3        (عِد)
    ///     وجل, Form I (ia), present maʿlūm   →   1 sukūn 2 fatḥa 3   (وْجَل)
    ///
    /// Used by: conjugate.
    private func stem(_ spec: ConjugationSpec, bab: Bab?) -> String? {
        guard let stems = MithalGrammar.stems(for: spec.form) else { return nil }
        switch stems {
        case .formI(let formI):
            // The past is one table for both verb types; the present is the verb
            // type's own, and a root of another type has none.
            switch spec.shape.stemChart {
            case .madiMalum:    return formI.madiMalum.resolve(bab: bab)
            case .madiMajhul:   return formI.madiMajhul.resolve(bab: bab)
            case .mudariMalum:  return formI.mudari[spec.root.verbType].flatMap { presentMalum($0.mudariMalum, spec, bab: bab) }
            case .mudariMajhul: return formI.mudari[spec.root.verbType]?.mudariMajhul.resolve(bab: bab)
            }
        case .mazid(let mazid):
            return mazid[spec.shape.stemChart].resolve(bab: bab)
        }
    }

    /// The Form I present maʿlūm stem for a bāb, which the command reads too. The
    /// bāb is never guessed: without one there is no stem.
    ///
    /// Used by: stem, for Form I's present maʿlūm and command.
    private func presentMalum(_ chart: MithalGrammar.FormIPresentMalum, _ spec: ConjugationSpec, bab: Bab?) -> String? {
        switch chart {
        case .sound(let stem):
            return stem.resolve(bab: bab)
        case .perBab(let rows):
            guard let bab, let row = rows[bab] else { return nil }
            switch row {
            case .template(let template):
                return template
            case .byFaaDrops(let keeps, let drops):
                // CHOICE: a root that doesn't say whether its wāw drops gets no
                // word, rather than one that keeps the wāw.
                switch spec.root.forms[spec.form]?.faaDrops {
                case true?:  return drops
                case false?: return keeps
                case nil:    return nil
                }
            }
        }
    }

    /// The whole command word, from the majzūm present `body` it stands on: the
    /// filled stem with its ending, before `norm`. The command drops the prefix
    /// and puts a new ḥaraka in front of the fāʾ, and a sākin fāʾ is then written
    /// as the letter that ḥaraka asks for, so the opening and the letter are
    /// decided together.
    ///
    ///     عِدْ        the wāw dropped, so the word opens on a vowel
    ///     اُوجُهْ  اِيجَلْ   a waṣl hamza, and the fāʾ is the long vowel of its ḥaraka
    ///     أَيْقِنْ      Form IV: a fatḥa in front, so the root's own letter
    ///     اِتَّصِلْ      a shadda can't open a word, any more than a sukūn can
    ///
    /// Read as scalars: `body` is indexed letter by mark, in the template's order.
    ///
    /// Used by: conjugate, for the command.
    private static func openingTheCommand(_ body: String, form: VerbForm, bab: Bab?, faa: Unicode.Scalar) -> String {
        let scalars = Array(body.unicodeScalars)
        // Form IV's hamza is the form's own and carries a fatḥa. The stem wrote و for
        // the present's ḍamma, which has gone with the prefix, so the root's letter
        // comes back: أَوْعِدْ, أَيْقِنْ.
        if form == .iv { return "أ" + String(Mark.fatha) + String(faa) + String(body.unicodeScalars.dropFirst()) }

        // Already opening on a vowelled letter: عِدْ, وَعِّدْ, تَوَعَّدْ.
        guard scalars.count > 1, scalars[1] == Mark.sukun || scalars[1] == Mark.shadda else { return body }

        // The waṣl's ḥaraka copies the present's ʿayn; only Form I can have a ḍamma there.
        let haraka = bab?.mudariVowel == .damma ? Mark.damma : Mark.kasra

        // VII and X open on their own prefix (نْوَعِدْ, سْتَوْجِبْ), not on the fāʾ,
        // which is left as it is.
        if scalars[0] != faa { return "ا" + String(haraka) + body }

        // The sākin fāʾ after the waṣl's ḥaraka is that ḥaraka's long vowel, so the
        // letter and its sukūn become the one letter, whatever the root had.
        let rest = String(body.unicodeScalars.dropFirst(2))
        if haraka == Mark.damma { return "ا" + String(Mark.damma) + "و" + rest }
        return "ا" + String(Mark.kasra) + "ي" + rest
    }

    /// The form's noun template filled with the root, with the same last steps as
    /// a word: مَوْعُود, مُوعِد, إِيعَاد, يَائِس.
    ///
    /// Used by: ConjugationService.derivedNoun.
    func derivedNoun(root: Root, form: VerbForm, type: DerivedNounType) -> String? {
        MithalGrammar.nounStems(for: form)[type].map {
            HamzaSeating.seatHamzas(Templates.unmarkMaddLetters(Templates.norm(Templates.fill($0, root.radicals))))
        }
    }

    /// The ism ẓarf by this verb type's rule: مَوْعِد, مَيْتَم.
    ///
    /// Used by: ConjugationService.derivedNoun.
    func regularIsmZarf(root: Root, bab: Bab) -> String? {
        MithalGrammar.ismZarfStem(bab: bab, verbType: root.verbType).map {
            HamzaSeating.seatHamzas(Templates.unmarkMaddLetters(Templates.norm(Templates.fill($0, root.radicals))))
        }
    }
}
