// The muḍāʿaf tables: the stems, the endings and the derived-noun stems.
//
// Written one row to a line, in the order of mudaaf-grammar.js, so each row
// reads against it. F D K S SH are the five marks under the JS's names.

private let F = Mark.fatha
private let D = Mark.damma
private let K = Mark.kasra
private let S = Mark.sukun
private let SH = Mark.shadda

/// The muḍāʿaf tables. One rule runs through them: the ʿayn and the lām merge
/// into one doubled letter where the ending lets the lām carry a ḥaraka, and
/// come apart where the ending puts a sukūn on it.
///
///     Form I past, sakin        1 fatḥa 2 shadda        →  مَدَّ
///     Form I past, mutaharrik   1 fatḥa 2 fatḥa 3       →  مَدَدْتُ
///
/// Used by: MudaafConjugator.
enum MudaafGrammar {
    /// A past chart's two templates: merged for a sākin slot, apart for a
    /// mutaḥarrik one.
    ///
    /// Used by: Stem.madi.
    struct MadiStem: Sendable {
        let sakin: String
        let mutaharrik: String

        subscript(endingClass: MadiEndingClass) -> String {
            switch endingClass {
            case .sakin:      return sakin
            case .mutaharrik: return mutaharrik
            }
        }
    }

    /// A present chart's two templates: merged for a muʿrab slot, apart for
    /// the two that nūn al-niswa makes mabnī. The command reads these too.
    ///
    /// Used by: Stem.mudari, Stem.perBab.
    struct MudariStem: Sendable {
        let murab: String
        let mabni: String

        subscript(endingClass: MudariEndingClass) -> String {
            switch endingClass {
            case .murab: return murab
            case .mabni: return mabni
            }
        }
    }

    /// A stem is a template with 1, 2 and 3 where the radicals go, leaving out
    /// the last radical's ḥaraka. A merged one has no 3: its shadda is the lām.
    ///
    /// CHOICE: a stem says how it is split, so the conjugator switches on the
    /// stem and keeps no list of forms.
    ///
    /// Used by: FormStems, MudaafConjugator.stem(for:slot:).
    enum Stem: Sendable {
        /// One template for every slot: the form's own shadda keeps the ʿayn
        /// and the lām apart, so nothing merges.
        case template(String)
        /// Form I maʿlūm present: one pair of templates for each bāb.
        case perBab([Bab: MudariStem])
        /// A past chart, split by the slot's past ending class.
        case madi(MadiStem)
        /// A present chart, split by the slot's present ending class.
        case mudari(MudariStem)
        /// The form has no such chart: Form VII has no passive, and Form IX has
        /// no charts.
        case noChart
    }

    /// The four stems of one form. The command has none of its own: it reads
    /// `mudariMalum`, the way every muḍāriʿ chart does.
    ///
    /// Used by: stems(for:), MudaafConjugator.stem(for:slot:).
    struct FormStems: Sendable {
        let madiMalum: Stem
        let madiMajhul: Stem
        let mudariMalum: Stem
        let mudariMajhul: Stem

        subscript(chart: StemChart) -> Stem {
            switch chart {
            case .madiMalum:    return madiMalum
            case .madiMajhul:   return madiMajhul
            case .mudariMalum:  return mudariMalum
            case .mudariMajhul: return mudariMajhul
            }
        }
    }

    // MARK: Stems

    /// The stems of a form. A template that is the form's sālim one names
    /// SalimGrammar's; only the ones where muḍāʿaf differs are written out.
    ///
    /// CHOICE: Form I, then the two forms that never merge, then the ones that
    /// do, with IX last; not numbered I to X.
    ///
    /// CHOICE: sālim's templates are named chart by chart inside muḍāʿaf's own
    /// `Stem`, through `salim`, bound once per form; not as one case holding
    /// sālim's whole `FormStems`, which the conjugator would have to switch on.
    ///
    /// ACCEPTED TRADE-OFF: each `!` stops the app, and the whole test run, on its
    /// line when sālim's chart gives no template there: no chart, or no row for
    /// the bāb asked.
    ///
    /// Used by: MudaafConjugator.stem(for:slot:).
    static func stems(for form: VerbForm) -> FormStems {
        switch form {
        case .i:
            let salim = SalimGrammar.stems(for: .i)
            return FormStems(
                // The merge drops the ʿayn's vowel, which is what tells the bābs
                // apart, so every bāb has the same merged past: مَدَّ, مَسَّ.
                // FUTURE FIX, Form I past by bāb: in the slots apart, bābs ia, uu
                // and ii bring that vowel back (مَسِسْتُ), but this row gives all a fatḥa.
                madiMalum: .madi(MadiStem(
                    sakin: "1\(F)2\(SH)",
                    mutaharrik: "1\(F)2\(F)3")),
                madiMajhul: .madi(MadiStem(
                    sakin: "1\(D)2\(SH)",
                    mutaharrik: salim.madiMajhul.resolve(bab: nil)!)),
                // In the present the ʿayn's vowel moves onto the fāʾ, so the bāb
                // is back: يَمُدُّ, يَفِرُّ.
                mudariMalum: .perBab([
                    .au: MudariStem(
                        murab: "1\(D)2\(SH)",
                        mabni: salim.mudariMalum.resolve(bab: .au)!),
                    .ai: MudariStem(
                        murab: "1\(K)2\(SH)",
                        mabni: salim.mudariMalum.resolve(bab: .ai)!),
                    .aa: MudariStem(
                        murab: "1\(F)2\(SH)",
                        mabni: salim.mudariMalum.resolve(bab: .aa)!),
                    .ia: MudariStem(
                        murab: "1\(F)2\(SH)",
                        mabni: salim.mudariMalum.resolve(bab: .ia)!),
                    .uu: MudariStem(
                        murab: "1\(D)2\(SH)",
                        mabni: salim.mudariMalum.resolve(bab: .uu)!),
                    .ii: MudariStem(
                        murab: "1\(K)2\(SH)",
                        mabni: salim.mudariMalum.resolve(bab: .ii)!),
                ]),
                mudariMajhul: .mudari(MudariStem(
                    murab: "1\(F)2\(SH)",                   // يُمَدُّ
                    mabni: salim.mudariMajhul.resolve(bab: nil)!))) // يُمْدَدْنَ

        // Forms II and V put their own shadda on the ʿayn (مَدَّدَ، تَمَدَّدَ), which
        // keeps the ʿayn and the lām apart: nothing merges, and every chart is
        // the sālim one.
        case .ii:
            let salim = SalimGrammar.stems(for: .ii)
            return FormStems(
                madiMalum: .template(salim.madiMalum.resolve(bab: nil)!),
                madiMajhul: .template(salim.madiMajhul.resolve(bab: nil)!),
                mudariMalum: .template(salim.mudariMalum.resolve(bab: nil)!),
                mudariMajhul: .template(salim.mudariMajhul.resolve(bab: nil)!))
        case .v:
            let salim = SalimGrammar.stems(for: .v)
            return FormStems(
                madiMalum: .template(salim.madiMalum.resolve(bab: nil)!),
                madiMajhul: .template(salim.madiMajhul.resolve(bab: nil)!),
                mudariMalum: .template(salim.mudariMalum.resolve(bab: nil)!),
                mudariMajhul: .template(salim.mudariMajhul.resolve(bab: nil)!))

        // The forms that merge. Each has the merged template it is known by, and
        // the one apart for the slots that put a sukūn on the lām, which is the
        // form's sālim stem.
        case .iii:
            let salim = SalimGrammar.stems(for: .iii)
            return FormStems(
                madiMalum: .madi(MadiStem(
                    sakin: "1\(F)ا2\(SH)",                  // مَادَّ
                    mutaharrik: salim.madiMalum.resolve(bab: nil)!)), // مَادَدْتُ
                // Apart in every slot, the sākin ones too: رُودِدَ.
                madiMajhul: .madi(MadiStem(
                    sakin: salim.madiMajhul.resolve(bab: nil)!,
                    mutaharrik: salim.madiMajhul.resolve(bab: nil)!)),
                mudariMalum: .mudari(MudariStem(
                    murab: "1\(F)ا2\(SH)",                  // يُمَادُّ
                    mabni: salim.mudariMalum.resolve(bab: nil)!)),
                mudariMajhul: .mudari(MudariStem(
                    murab: "1\(F)ا2\(SH)",
                    mabni: salim.mudariMajhul.resolve(bab: nil)!)))
        case .iv:
            let salim = SalimGrammar.stems(for: .iv)
            return FormStems(
                madiMalum: .madi(MadiStem(
                    sakin: "أ\(F)1\(F)2\(SH)",              // أَمَدَّ
                    mutaharrik: salim.madiMalum.resolve(bab: nil)!)), // أَحْبَبْتُ
                madiMajhul: .madi(MadiStem(
                    sakin: "أ\(D)1\(K)2\(SH)",              // أُمِدَّ
                    mutaharrik: salim.madiMajhul.resolve(bab: nil)!)),
                mudariMalum: .mudari(MudariStem(
                    murab: "1\(K)2\(SH)",                   // يُمِدُّ
                    mabni: salim.mudariMalum.resolve(bab: nil)!)), // يُحْبِبْنَ
                mudariMajhul: .mudari(MudariStem(
                    murab: "1\(F)2\(SH)",                   // يُمَدُّ
                    mabni: salim.mudariMajhul.resolve(bab: nil)!)))
        case .vi:
            let salim = SalimGrammar.stems(for: .vi)
            return FormStems(
                madiMalum: .madi(MadiStem(
                    sakin: "ت\(F)1\(F)ا2\(SH)",             // تَمَادَّ
                    mutaharrik: salim.madiMalum.resolve(bab: nil)!)),
                // Apart in every slot, the sākin ones too: تُرُودِدَ.
                madiMajhul: .madi(MadiStem(
                    sakin: salim.madiMajhul.resolve(bab: nil)!,
                    mutaharrik: salim.madiMajhul.resolve(bab: nil)!)),
                mudariMalum: .mudari(MudariStem(
                    murab: "ت\(F)1\(F)ا2\(SH)",             // يَتَمَادُّ
                    mabni: salim.mudariMalum.resolve(bab: nil)!)),
                mudariMajhul: .mudari(MudariStem(
                    murab: "ت\(F)1\(F)ا2\(SH)",
                    mabni: salim.mudariMajhul.resolve(bab: nil)!)))
        case .vii:
            let salim = SalimGrammar.stems(for: .vii)
            return FormStems(
                madiMalum: .madi(MadiStem(
                    sakin: "ا\(K)ن\(S)1\(F)2\(SH)",         // اِنْمَدَّ
                    mutaharrik: salim.madiMalum.resolve(bab: nil)!)),
                // Lāzim: no passive.
                madiMajhul: .noChart,
                mudariMalum: .mudari(MudariStem(
                    murab: "ن\(S)1\(F)2\(SH)",              // يَنْمَدُّ
                    mabni: salim.mudariMalum.resolve(bab: nil)!)),
                mudariMajhul: .noChart)
        case .viii:
            let salim = SalimGrammar.stems(for: .viii)
            return FormStems(
                madiMalum: .madi(MadiStem(
                    sakin: "ا\(K)1\(S)ت\(F)2\(SH)",         // اِمْتَدَّ
                    mutaharrik: salim.madiMalum.resolve(bab: nil)!)), // اِمْتَدَدْتُ
                madiMajhul: .madi(MadiStem(
                    sakin: "ا\(D)1\(S)ت\(D)2\(SH)",         // اُمْتُدَّ
                    mutaharrik: salim.madiMajhul.resolve(bab: nil)!)),
                mudariMalum: .mudari(MudariStem(
                    murab: "1\(S)ت\(F)2\(SH)",              // يَمْتَدُّ
                    mabni: salim.mudariMalum.resolve(bab: nil)!)), // يَمْتَدِدْنَ
                mudariMajhul: .mudari(MudariStem(
                    murab: "1\(S)ت\(F)2\(SH)",              // يُمْتَدُّ
                    mabni: salim.mudariMajhul.resolve(bab: nil)!)))
        case .x:
            let salim = SalimGrammar.stems(for: .x)
            return FormStems(
                madiMalum: .madi(MadiStem(
                    sakin: "ا\(K)س\(S)ت\(F)1\(F)2\(SH)",        // اِسْتَمَدَّ
                    mutaharrik: salim.madiMalum.resolve(bab: nil)!)), // اِسْتَمْدَدْتَ
                madiMajhul: .madi(MadiStem(
                    sakin: "ا\(D)س\(S)ت\(D)1\(K)2\(SH)",        // اُسْتُمِدَّ
                    mutaharrik: salim.madiMajhul.resolve(bab: nil)!)),
                mudariMalum: .mudari(MudariStem(
                    murab: "س\(S)ت\(F)1\(K)2\(SH)",             // يَسْتَمِدُّ
                    mabni: salim.mudariMalum.resolve(bab: nil)!)),
                mudariMajhul: .mudari(MudariStem(
                    murab: "س\(S)ت\(F)1\(F)2\(SH)",             // يُسْتَمَدُّ
                    mabni: salim.mudariMajhul.resolve(bab: nil)!)))

        // Recognition only, and the muḍāʿaf has no stems to name it by.
        // CHOICE: four `.noChart` stems, not a missing entry, so every form has a case.
        case .ix:
            return FormStems(
                madiMalum: .noChart,
                madiMajhul: .noChart,
                mudariMalum: .noChart,
                mudariMajhul: .noChart)
        }
    }

    // MARK: Endings

    /// The ending a slot takes in a chart's ending set: the sālim one, except in
    /// the majzūm, which takes the manṣūb row. A merged lām can't carry the
    /// jazm's sukūn, so it keeps its idghām with a fatḥa:
    ///
    ///     لَمْ يَمُدَّ      not   لَمْ يَمْدُدْ
    ///
    /// Both are classical; this is the one the engine commits to.
    ///
    /// CHOICE: the rows are read from SalimGrammar, not written out again: only
    /// the majzūm's differs.
    ///
    /// Used by: MudaafConjugator, for every form without an ending of its own.
    static func ending(_ set: EndingSet, _ slot: PronounSlot) -> Affix {
        switch set {
        case .madi:       return SalimGrammar.ending(.madi, slot)
        case .mudariRaf:  return SalimGrammar.ending(.mudariRaf, slot)
        case .mudariNasb: return SalimGrammar.ending(.mudariNasb, slot)
        case .mudariJazm: return SalimGrammar.ending(.mudariNasb, slot)
        }
    }

    /// The ending a form takes in place of the one above, or nil where it takes
    /// that one. Forms II and V never merge, so their lām takes the jazm's sukūn
    /// like a sound verb's: يُظَلِّلْ, not يُظَلِّلَ.
    ///
    /// CHOICE: the two rows that differ and a default, not a row for each form
    /// and ending set.
    ///
    /// Used by: MudaafConjugator.
    static func formEnding(_ form: VerbForm, _ set: EndingSet, _ slot: PronounSlot) -> Affix? {
        switch (form, set) {
        case (.ii, .mudariJazm): return SalimGrammar.ending(.mudariJazm, slot)
        case (.v, .mudariJazm):  return SalimGrammar.ending(.mudariJazm, slot)
        // Every other form, in every set, takes the verb type's endings.
        default:                 return nil
        }
    }

    // MARK: Derived nouns (al-mushtaqqāt)

    /// The three noun templates of one form, in the sālim's shape. A noun the
    /// form doesn't have is nil.
    ///
    /// CHOICE: the sālim's type under this name, not a copy of it.
    ///
    /// Used by: nounStems(for:).
    typealias NounStems = SalimGrammar.NounStems

    /// The noun templates of a form. The ʿayn and the lām merge wherever the
    /// pattern puts them side by side, and stay apart where it doesn't:
    /// مَمْدُود keeps both dāls because a wāw sits between them.
    ///
    /// ACCEPTED TRADE-OFF, noun stems written out: Forms II and V, and the nouns
    /// that stay apart in I, IV, VII, VIII and X, are sālim's templates written
    /// out again. Only the verb stems name sālim's.
    ///
    /// Used by: MudaafConjugator.derivedNoun.
    static func nounStems(for form: VerbForm) -> NounStems {
        switch form {
        case .i:
            // The masdar of Form I is samāʿī: it is stored per root, not built.
            return NounStems(
                ismFail: "1\(F)ا2\(SH)",                        // مَادّ
                ismMaful: "م\(F)1\(S)2\(D)و3",                  // مَمْدُود: apart
                masdar: nil)
        case .ii:
            return NounStems(
                ismFail: "م\(D)1\(F)2\(SH)\(K)3",               // مُمَدِّد: apart
                ismMaful: "م\(D)1\(F)2\(SH)\(F)3",              // مُمَدَّد
                masdar: "ت\(F)1\(S)2\(K)ي3")                    // تَمْدِيد
        case .iii:
            return NounStems(
                ismFail: "م\(D)1\(F)ا2\(SH)",                   // مُمَادّ
                ismMaful: "م\(D)1\(F)ا2\(SH)",                  // مُمَادّ
                masdar: "م\(D)1\(F)ا2\(SH)\(F)ة")               // مُمَادَّة
        case .iv:
            return NounStems(
                ismFail: "م\(D)1\(K)2\(SH)",                    // مُمِدّ
                ismMaful: "م\(D)1\(F)2\(SH)",                   // مُمَدّ
                masdar: "إ\(K)1\(S)2\(F)ا3")                    // إِمْدَاد: apart
        case .v:
            return NounStems(
                ismFail: "م\(D)ت\(F)1\(F)2\(SH)\(K)3",
                ismMaful: "م\(D)ت\(F)1\(F)2\(SH)\(F)3",
                masdar: "ت\(F)1\(F)2\(SH)\(D)3")
        case .vi:
            return NounStems(
                ismFail: "م\(D)ت\(F)1\(F)ا2\(SH)",              // مُتَمَادّ
                ismMaful: "م\(D)ت\(F)1\(F)ا2\(SH)",
                masdar: "ت\(F)1\(F)ا2\(SH)")                    // تَمَادّ
        case .vii:
            // Lāzim: nothing is done to the object, so no ism mafʿūl.
            return NounStems(
                ismFail: "م\(D)ن\(S)1\(F)2\(SH)",               // مُنْمَدّ
                ismMaful: nil,
                masdar: "ا\(K)ن\(S)1\(K)2\(F)ا3")               // اِنْمِدَاد: apart
        case .viii:
            return NounStems(
                ismFail: "م\(D)1\(S)ت\(F)2\(SH)",               // مُمْتَدّ
                ismMaful: "م\(D)1\(S)ت\(F)2\(SH)",
                masdar: "ا\(K)1\(S)ت\(K)2\(F)ا3")               // اِمْتِدَاد: apart
        case .ix:
            return NounStems(
                ismFail: nil,
                ismMaful: nil,
                masdar: nil)
        case .x:
            return NounStems(
                ismFail: "م\(D)س\(S)ت\(F)1\(K)2\(SH)",          // مُسْتَمِدّ
                ismMaful: "م\(D)س\(S)ت\(F)1\(F)2\(SH)",         // مُسْتَمَدّ
                masdar: "ا\(K)س\(S)ت\(K)1\(S)2\(F)ا3")          // اِسْتِمْدَاد
        }
    }

    /// The ism ẓarf of Form I, the ʿayn and the lām merged and the vowel moved to the fāʾ: a
    /// kasra where the present has one, a fatḥa everywhere else.
    ///
    ///     يَحِلُّ → مَحِلّ      يَمُرُّ → مَمَرّ
    ///
    /// Used by: MudaafConjugator.regularIsmZarf.
    static func ismZarfStem(bab: Bab) -> String {
        switch bab.mudariVowel {
        case .kasra:         return "م\(F)1\(K)2\(SH)"
        case .fatha, .damma: return "م\(F)1\(F)2\(SH)"
        }
    }
}
