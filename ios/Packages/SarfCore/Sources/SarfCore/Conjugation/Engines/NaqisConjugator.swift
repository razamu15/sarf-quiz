// The engine for defective (nāqiṣ) verbs, whose lām is و or ي.

/// Builds the words of a defective root: دَعَا يَدْعُو، رَمَى يَرْمِي، رَضِيَ يَرْضَى. The weak letter is
/// the lām, the very letter the endings attach to, so the stem depends on the slot and the mood
/// as well as the chart.
///
///     رمي, Form I (ai), past, 3mp
///       stem    1 fatḥa 2 fatḥa      →  رَمَ       (a dropping slot, so the lām goes)
///       ending  وا, its ḍamma left   →  رَمَوْا     (the stem ends on its own fatḥa, and fatḥa + و
///                                                  takes a sukūn)
///
/// One fact decides every sukūn where the lām meets the ending. ḍamma + و and kasra + ي are one long
/// vowel and take nothing; fatḥa + و and fatḥa + ي are a fatḥa and a consonant, which takes a sukūn:
///
///     رَمَيْتُ  رُمِيتُ      يُرْمَيْنَ  يَرْمِينَ      رَمَوْا  رُمُوا
///
/// ConjugationService has already checked that the word can exist. This answers nil only when the
/// nāqiṣ tables have no pattern for it: Form I's maʿlūm without a bāb or in a bāb the tables don't
/// have, a chart the form doesn't have, or Form IX.
///
/// Everything here works on Unicode scalars, because it reads the mark beside a letter, which a
/// `Character` holds together with the letter.
///
/// Used by: ConjugationService (through `engines`), and the nāqiṣ tests through `withEngine`.
struct NaqisConjugator: VerbTypeConjugator {
    /// One word: the slot's stem, changed for the mood where the lām carries it, joined to its
    /// ending across the weak letter, then the prefix or the command's opening, and last the
    /// long-vowel spelling and the hamza seats.
    ///
    /// Used by: ConjugationService.conjugate, and conjugateTable for a whole chart.
    func conjugate(_ spec: ConjugationSpec, slot: PronounSlot) -> String? {
        let bab = spec.root.bab(for: spec.form)
        guard let chartStems = chartStems(spec, bab: bab) else { return nil }
        let ending = NaqisGrammar.ending(spec.shape.endingSet, slot)

        // The slot's stem. Every stem but the regular one ends on its own ḥaraka (رَمَ in رَمَوْا),
        // so the ending adds none.
        let stem: String
        var stemCarriesItsHaraka = false
        var extraHaraka = Vocalization.unmarked
        switch chartStems {
        case .madi(.fathaAyn(let regular, let dropping)):
            if NaqisGrammar.droppingSlotsMadi.contains(slot) {
                stem = dropping
                stemCarriesItsHaraka = true
            } else {
                stem = regular
            }
        case .madi(.kasraAyn(let regular, let thirdMascPlural)):
            if slot == .p3mp {
                stem = thirdMascPlural
                stemCarriesItsHaraka = true
            } else {
                stem = regular
            }
            // On a kasra ʿayn the 3ms lām stays a consonant and takes the ending's fatḥa (رَضِيَ،
            // رُمِيَ). A fatḥa ʿayn's 3ms ends bare, for the spelling below to make رَمَى.
            if slot == .p3ms { extraHaraka = .vowel(.fatha) }
        case .mudari(let stems):
            if NaqisGrammar.droppingSlotsMudari.contains(slot) {
                // The ʿayn's ḥaraka before the ending's yāʾ is not the one before its wāw.
                stem = slot == .p2fs ? stems.femSingular : stems.mascPlural
                stemCarriesItsHaraka = true
            } else {
                stem = stems.regular
            }
        }

        // The stem changes with the mood, so the moods are worked here, not in the endings. Only the
        // five slots with nothing after the lām show it; the rest keep or drop a nūn, which the
        // endings already do.
        var template = stem
        if spec.tense == .mudari && spec.mood == .nasb {
            if weakLetterTakesNasbFatha(spec, bab: bab) {
                if slot.marksMoodOnLastRadical { extraHaraka = .vowel(.fatha) }
            }
            // Otherwise the lām is an alif maqṣūra, which takes no ḥaraka: لَنْ يَرْضَى is يَرْضَى.
        }
        if spec.tense == .mudari && spec.mood == .jazm {
            // The jazm drops the weak letter: لَمْ يَرْمِ، لَمْ يَدْعُ.
            if slot.marksMoodOnLastRadical { template = Self.droppingTheLastLetter(of: stem) }
        }
        // The command is that majzūm without its prefix, so it drops the letter too: اِرْمِ، اُدْعُ.
        if spec.tense == .amr && slot.marksMoodOnLastRadical {
            template = Self.droppingTheLastLetter(of: stem)
        }

        let filledStem = Templates.fill(template, spec.root.radicals)
        let joined = joinAcrossWeakLetter(filledStem, ending, stemCarriesItsHaraka: stemCarriesItsHaraka)
        var word = Templates.joinEnding(filledStem, joined) + extraHaraka.string

        switch spec.tense {
        case .madi:
            break
        case .mudari:
            // The letter is a fact about the pronoun, the ḥaraka one about the form and voice.
            let letter = String(slot.mudariPrefixLetter)
            let haraka = String(spec.form.mudariPrefixHaraka[spec.voice].scalar)
            word = letter + haraka + word
        case .amr:
            // The command drops the prefix, and props a hamza in its place where the stem is left
            // opening on a sukūn.
            word = Templates.amrOpening(form: spec.form, stem: template, bab: bab) + word
        }

        // The long vowel is spelled from the finished word, where only the slots with nothing after
        // the lām still end on it. Then the seats: أدي is stored with its hamza on an alif, which
        // يُؤَدِّي needs on a wāw.
        return HamzaSeating.seatHamzas(weakLetterSwap(Templates.norm(word)))
    }

    /// The form's noun template filled with the root: رَامِي، مَدْعُوّ، اِقْتِضَاء.
    ///
    /// Used by: ConjugationService.derivedNoun.
    func derivedNoun(root: Root, form: VerbForm, type: DerivedNounType) -> String? {
        guard let nounStem = NaqisGrammar.nounStems(for: form)[type] else { return nil }
        let template: String?
        switch nounStem {
        case .template(let stem):
            template = stem
        case .perVerbType(let stems):
            // Form I's ism mafʿūl, where the root's own lām shows: مَدْعُوّ مَرْمِيّ.
            template = stems[root.verbType]
        }
        return template.map { HamzaSeating.seatHamzas(Templates.norm(Templates.fill($0, root.radicals))) }
    }

    // MARK: Picking the stems

    /// The stems of one chart, past or present.
    ///
    /// Used by: chartStems(_:bab:), conjugate.
    private enum ChartStems {
        case madi(NaqisGrammar.MadiStems)
        case mudari(NaqisGrammar.MudariStems)
    }

    /// The stems of the spec's chart, with Form I's maʿlūm looked up by bāb, or nil when the tables
    /// have none. The command reads the muḍāriʿ maʿlūm stems.
    ///
    /// Used by: conjugate.
    private func chartStems(_ spec: ConjugationSpec, bab: Bab?) -> ChartStems? {
        guard let stems = NaqisGrammar.stems(for: spec.form) else { return nil }
        switch stems {
        case .formI(let formI):
            // The maʿlūm differs by bāb, and is never guessed without one. The majhūl is one pattern
            // for every bāb.
            switch spec.shape.stemChart {
            case .madiMalum:    return bab.flatMap { formI.madiMalum[$0] }.map(ChartStems.madi)
            case .madiMajhul:   return .madi(formI.madiMajhul)
            case .mudariMalum:  return bab.flatMap { formI.mudariMalum[$0] }.map(ChartStems.mudari)
            case .mudariMajhul: return .mudari(formI.mudariMajhul)
            }
        case .mazid(let mazid):
            switch spec.shape.stemChart {
            case .madiMalum:    return .madi(mazid.madiMalum)
            case .madiMajhul:   return mazid.madiMajhul.map(ChartStems.madi)
            case .mudariMalum:  return .mudari(mazid.mudariMalum)
            case .mudariMajhul: return mazid.mudariMajhul.map(ChartStems.mudari)
            }
        }
    }

    // MARK: The weak lām

    /// Whether the weak letter is a long vowel here rather than a consonant: ḍamma + و, or kasra + ي.
    /// Every other pairing is a ḥaraka and a consonant.
    ///
    ///     رُمِي + تُ   →   رُمِيتُ     (kasra + ي: long)
    ///     رَمَي + تُ   →   رَمَيْتُ     (fatḥa + ي: a consonant)
    ///
    /// Used by: joinAcrossWeakLetter.
    private func isLongVowel(_ harakaBefore: Unicode.Scalar?, _ weakLetter: Unicode.Scalar) -> Bool {
        if weakLetter == "و" && harakaBefore == Mark.damma { return true }
        if weakLetter == "ي" && harakaBefore == Mark.kasra { return true }
        return false
    }

    /// The ending as it joins a filled stem, once the weak letter has had its say. The weak letter is
    /// either the last of the stem or the first of the ending, and the rule is the same at both:
    ///
    ///     stem ends in it      رَمَي + تُ  →  sukūn     رُمِي + تُ  →  nothing
    ///     ending starts with   رَمَ + وا   →  رَمَوْا    رُمُ + وا   →  رُمُوا
    ///
    /// An ending with no letters is left alone: رَمَي must reach the spelling step still ending on
    /// its yāʾ, or it can't become رَمَى.
    ///
    /// Used by: conjugate.
    private func joinAcrossWeakLetter(_ filledStem: String, _ affix: Affix, stemCarriesItsHaraka: Bool) -> Affix {
        if affix.suffix.isEmpty { return affix }

        // A stem that ends on its own ḥaraka takes none from the ending.
        let mark = stemCarriesItsHaraka ? Vocalization.unmarked : affix.mark

        let stem = Array(filledStem.unicodeScalars)
        let last = stem.last
        if let last, last == "و" || last == "ي" {
            // An ending that brings a vowel wins outright: the weak letter is a consonant carrying
            // it. رَمَيَا, رُمِيَتْ
            if case .vowel = mark { return Affix(mark, affix.suffix) }
            if isLongVowel(stem.dropLast().last, last) { return Affix(.unmarked, affix.suffix) }
            return Affix(.sukun, affix.suffix)
        }

        let suffix = Array(affix.suffix.unicodeScalars)
        let first = suffix[0]
        if first == "و" || first == "ي" {
            if isLongVowel(last, first) { return Affix(mark, affix.suffix) }
            var marked = String.UnicodeScalarView()
            marked.append(first)
            marked.append(Mark.sukun)
            marked.append(contentsOf: suffix.dropFirst())
            return Affix(mark, String(marked))
        }
        return Affix(mark, affix.suffix)
    }

    /// The word with a final weak letter spelled for the ḥaraka before it: fatḥa gives ى, or ا for a
    /// wāw (دَعَا against رَمَى); ḍamma gives و; kasra gives ي. It is meant for a lām left at the end
    /// of the word (رَمَي، يَرْضَي). The one ending that ends on a yāʾ, 2fs's (تَرْمِي، تَرْضَيْ),
    /// comes out as it went in.
    ///
    /// The ḥaraka is the scalar before the letter, or the one before that when it is a shadda: in
    /// NFC a shadda sorts after the vowel on its letter (بَقَّي is ب َ ق َ ّ ي).
    ///
    /// Used by: conjugate, on the finished word.
    private func weakLetterSwap(_ word: String) -> String {
        let scalars = Array(word.unicodeScalars)
        guard let weakLetter = scalars.last, weakLetter == "و" || weakLetter == "ي" else { return word }
        let before = scalars.dropLast()
        let harakaBefore = before.last == Mark.shadda ? before.dropLast().last : before.last
        let body = String(String.UnicodeScalarView(before))

        if harakaBefore == Mark.fatha && weakLetter == "و" { return body + "ا" }
        if harakaBefore == Mark.fatha { return body + "ى" }
        if harakaBefore == Mark.damma { return body + "و" }
        if harakaBefore == Mark.kasra { return body + "ي" }
        return word
    }

    /// Whether the weak lām of a present can carry the naṣb's fatḥa. A kasra or ḍamma on the ʿayn
    /// leaves a real yāʾ or wāw (لَنْ يَرْمِيَ، لَنْ يَدْعُوَ); a fatḥa makes it an alif maqṣūra,
    /// which can't (لَنْ يَرْضَى). Form I reads the ʿayn's vowel off its bāb, a mazīd form off
    /// `mazidMudariAyn`. Every passive present ends in ـَى.
    ///
    /// Used by: conjugate, for the naṣb.
    private func weakLetterTakesNasbFatha(_ spec: ConjugationSpec, bab: Bab?) -> Bool {
        if spec.voice == .majhul { return false }
        if spec.form == .i { return bab == .au || bab == .ai }
        return NaqisGrammar.mazidMudariAyn(spec.form) == .kasra
    }

    /// The template without its last scalar, the weak lām or the 3 that stands for it.
    ///
    ///     1ْ2ِ3 (يَرْمِي)   →   1ْ2ِ (يَرْمِ)
    ///
    /// Read as scalars: a `Character` holds the letter and its marks together.
    ///
    /// Used by: conjugate, for the majzūm and the command.
    private static func droppingTheLastLetter(of template: String) -> String {
        String(String.UnicodeScalarView(template.unicodeScalars.dropLast()))
    }

    /// The ism ẓarf by this verb type's rule: مَجْرَى, مَدْعَى.
    ///
    /// Used by: ConjugationService.derivedNoun.
    func regularIsmZarf(root: Root, bab: Bab) -> String? {
        HamzaSeating.seatHamzas(Templates.norm(Templates.fill(NaqisGrammar.ismZarfStem, root.radicals)))
    }
}
