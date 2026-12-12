// The engine for hollow (ajwaf) verbs.

/// Builds the words of a hollow root, whose ʿayn is و or ي: a stem from its form,
/// chart and slot, an ending from its slot, and for the present and the command
/// a prefix on the front.
///
///     قول, Form I (au), past, 1s
///       stem    1 ḍamma 3          →  قُل     (a mutaḥarrik ending, so the ʿayn drops)
///       ending  sukūn + تُ         →  قُلْتُ
///
/// Unlike sālim's, the stem depends on the slot: whether the weak letter survives
/// depends on what the ending does to the letter after it.
///
/// ConjugationService has already checked that the word can exist. This answers
/// nil only when the ajwaf tables have no pattern for it: Form I without a bāb or
/// in a bāb the tables don't have, or a chart the form doesn't have.
///
/// Used by: ConjugationService (through `engines`), and the ajwaf tests through
/// `withEngine`.
struct AjwafConjugator: VerbTypeConjugator {
    func conjugate(_ spec: ConjugationSpec, slot: PronounSlot) -> String? {
        let bab = spec.root.bab(for: spec.form)
        let ending = AjwafGrammar.ending(spec.shape.endingSet, slot)
        guard let stem = stem(spec, bab: bab, slot: slot, ending: ending) else { return nil }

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
            // The command drops the prefix. A Form I stem never opens on a sukūn
            // once the ʿayn has dropped (قُلْ سِرْ خَفْ); a mazīd one may, and gets
            // its hamza as in sālim (اِنْقَدْ).
            word = Templates.amrOpening(form: spec.form, stem: stem, bab: bab) + joined
        }
        // FUTURE FIX, hamza seating: no seating pass runs here, and no test checks
        // that a word needs none. No hollow root has a hamza today; جاء would be
        // the first.
        return Templates.norm(word)
    }

    /// The stem template of one word, or nil when the tables have none.
    ///
    /// A contracting chart has two stems, and the two tenses draw the line between
    /// them differently: the past by the slot's ending class (قَالَ قُلْتُ), the
    /// present and the command by whether the ending puts a sukūn on the last
    /// radical (يَقُولُ, but يَقُلْ يَقُلْنَ قُلْ). No one grammatical category
    /// covers both nūn al-niswa and the majzūm slots, so that one is read off the
    /// ending.
    ///
    /// Used by: conjugate.
    private func stem(_ spec: ConjugationSpec, bab: Bab?, slot: PronounSlot, ending: Affix) -> String? {
        guard let stems = AjwafGrammar.stems(for: spec.form) else { return nil }
        switch stems {
        case .sound(let sound):
            // II, III, V and VI never contract: one stem, the sālim one.
            return sound[spec.shape.stemChart].resolve(bab: bab)
        case .formI(let formI):
            // The maʿlūm differs by bāb, and is never guessed without one. The
            // majhūl is one pattern for every bāb.
            switch spec.shape.stemChart {
            case .madiMalum:    return bab.flatMap { formI.madiMalum[$0] }.map { madiStem($0, slot) }
            case .madiMajhul:   return madiStem(formI.madiMajhul, slot)
            case .mudariMalum:  return bab.flatMap { formI.mudariMalum[$0] }.map { mudariStem($0, ending) }
            case .mudariMajhul: return mudariStem(formI.mudariMajhul, ending)
            }
        case .contractingMazid(let mazid):
            switch spec.shape.stemChart {
            case .madiMalum:    return madiStem(mazid.madiMalum, slot)
            case .madiMajhul:   return mazid.madiMajhul.map { madiStem($0, slot) }
            case .mudariMalum:  return mudariStem(mazid.mudariMalum, ending)
            case .mudariMajhul: return mazid.mudariMajhul.map { mudariStem($0, ending) }
            }
        }
    }

    /// The past stem a slot takes: قَال for a sākin ending, قُل for a mutaḥarrik one.
    ///
    /// Used by: stem, for every contracting past chart.
    private func madiStem(_ stems: AjwafGrammar.MadiStems, _ slot: PronounSlot) -> String {
        switch slot.madiEndingClass {
        case .sakin:      return stems.sakin
        case .mutaharrik: return stems.mutaharrik
        }
    }

    /// The present or command stem an ending takes: قُل where the ending puts a
    /// sukūn on the last radical, قُول otherwise.
    ///
    /// Used by: stem, for every contracting present chart and the command.
    private func mudariStem(_ stems: AjwafGrammar.MudariStems, _ ending: Affix) -> String {
        ending.mark == .sukun ? stems.withSukun : stems.withoutSukun
    }

    func derivedNoun(root: Root, form: VerbForm, type: DerivedNounType) -> String? {
        guard let nounStem = AjwafGrammar.nounStems(for: form)[type] else { return nil }
        let template: String?
        switch nounStem {
        case .template(let stem):
            template = stem
        case .perVerbType(let stems):
            // Form I's ism mafʿūl, where the weak letter itself shows: مَقُول مَبِيع.
            template = stems[root.verbType]
        }
        return template.map { Templates.norm(Templates.fill($0, root.radicals)) }
    }

    /// The ism ẓarf by this verb type's rule: مَكَان, مَبِيت.
    ///
    /// Used by: ConjugationService.derivedNoun.
    func regularIsmZarf(root: Root, bab: Bab) -> String? {
        Templates.norm(Templates.fill(AjwafGrammar.ismZarfStem(bab: bab), root.radicals))
    }
}
