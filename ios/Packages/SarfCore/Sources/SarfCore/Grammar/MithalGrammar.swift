// The mithāl tables: the stems, the endings and the derived-noun stems.
//
// Written one row to a line, Form I first. Where a chart, an ending set or a
// noun is sālim's, the row names sālim's; only the rows where mithāl differs are
// written out. F D K S SH are the five marks.

private let F = Mark.fatha
private let D = Mark.damma
private let K = Mark.kasra
private let S = Mark.sukun
private let SH = Mark.shadda

/// The mithāl tables. The fāʾ is و or ي, and the ḥaraka in front of it decides
/// how it is written:
///   - after a fatḥa it is a consonant, the root's own letter: يَوْجَلُ يَيْقَنُ
///   - after a ḍamma it is a long ū, so و whatever the root has: يُوقِنُ مُوعِد
///   - after a kasra it is a long ī, so ي: إِيعَاد اِيقَنْ
///
/// In Form I's present a kasra on the ʿayn crushes the wāw out: وَعَدَ يَعِدُ.
///
/// Used by: MithalConjugator.
enum MithalGrammar {
    /// One bāb's row in the wāwī Form I present: one stem, or two where the bāb's
    /// own vowels can't say whether the wāw drops.
    ///
    ///     ai   2 kasra 3                       يَصِلُ     the wāw drops
    ///     ia   keeps   1 sukūn 2 fatḥa 3       يَوْجَلُ
    ///          drops   2 fatḥa 3               يَسَعُ
    ///
    /// CHOICE: bāb ia's second reading sits on bāb ia's row, so the conjugator
    /// names no bāb and only this row reads the root's `faaDrops`.
    ///
    /// Used by: FormIPresentMalum.perBab, MithalConjugator.
    enum WawiBabStem: Sendable {
        case template(String)
        /// Picked by the root's `faaDrops`: whether its fatḥa on the ʿayn is an
        /// opened kasra (وَسِعَ يَسَعُ) or its own (وَجِلَ يَوْجَلُ).
        case byFaaDrops(keeps: String, drops: String)
    }

    /// A Form I present maʿlūm chart, which the command reads too.
    ///
    /// Used by: FormIPresentStems, MithalConjugator.
    enum FormIPresentMalum: Sendable {
        /// Sālim's, bāb by bāb.
        ///
        /// CHOICE: the root's `faaDrops` is not read here.
        case sound(SalimGrammar.Stem)
        /// One row per bāb, written out because the wāw drops in some.
        case perBab([Bab: WawiBabStem])
    }

    /// One verb type's Form I present stems.
    ///
    /// Used by: FormIStems.mudari, MithalConjugator.
    struct FormIPresentStems: Sendable {
        let mudariMalum: FormIPresentMalum
        let mudariMajhul: SalimGrammar.Stem
    }

    /// Form I's stems. The past is sālim's for both verb types: a weak fāʾ in the
    /// past is a plain consonant (وَعَدَ is built like نَصَرَ). The present is each
    /// verb type's own, keyed by it.
    ///
    /// CHOICE: keyed by `VerbType`, so a root of another type has no present.
    ///
    /// Used by: FormStemShape.formI, MithalConjugator.
    struct FormIStems: Sendable {
        let madiMalum: SalimGrammar.Stem
        let madiMajhul: SalimGrammar.Stem
        let mudari: [VerbType: FormIPresentStems]
    }

    /// How one form's stems are given: Form I's, or a mazīd form's four charts.
    ///
    /// CHOICE: the table says which shape a form has, so the conjugator keeps no
    /// check for Form I. The forms that are sālim's whole are `.mazid` like IV,
    /// VIII and X: the conjugator does the same with all of them.
    ///
    /// Used by: stems(for:), MithalConjugator.
    enum FormStemShape: Sendable {
        case formI(FormIStems)
        /// Each chart is sālim's or written out here.
        case mazid(SalimGrammar.FormStems)
    }

    // MARK: Stems

    /// The stems of a form, or nil for Form IX. The command reads the muḍāriʿ
    /// maʿlūm stems, as in every verb type.
    ///
    /// CHOICE: the cases run I, the forms that are sālim's whole (II, III, V, VI,
    /// VII), then IV, VIII and X, then IX: not `VerbForm`'s order.
    ///
    /// CHOICE: a chart that is sālim's names sālim's whole; a chart that differs is
    /// written out whole, every bāb row of it (the wāwī present's au, ia and uu
    /// rows are sālim's, and are written out with the rest).
    ///
    /// Used by: MithalConjugator.
    static func stems(for form: VerbForm) -> FormStemShape? {
        switch form {
        case .i:
            let salim = SalimGrammar.stems(for: .i)
            return .formI(FormIStems(
                madiMalum: salim.madiMalum,                                       // وَعَدَ وَجِلَ وَجُهَ يَقِنَ
                madiMajhul: salim.madiMajhul,                                     // وُعِدَ
                mudari: [
                    .mithalWaw: FormIPresentStems(
                        // A kasra on the ʿayn crushes the wāw out between it and the
                        // prefix's fatḥa. A ḍamma, or a fatḥa of the bāb's own, leaves it room.
                        mudariMalum: .perBab([
                            .au: .template("1\(S)2\(D)3"),                        // ḍamma: the wāw stays
                            .ai: .template("2\(K)3"),                             // kasra: it drops       وَصَلَ يَصِلُ
                            .aa: .template("2\(F)3"),                             // an opened kasra       وَضَعَ يَضَعُ
                            .ia: .byFaaDrops(keeps: "1\(S)2\(F)3",                // its own fatḥa         وَجِلَ يَوْجَلُ
                                             drops: "2\(F)3"),                    // an opened kasra       وَسِعَ يَسَعُ
                            .uu: .template("1\(S)2\(D)3"),                        // ḍamma: the wāw stays  وَجُهَ يَوْجُهُ
                            .ii: .template("2\(K)3"),                             // kasra: it drops       وَرِثَ يَرِثُ
                        ]),
                        // The prefix's ḍamma gives the wāw room in every bāb.
                        mudariMajhul: salim.mudariMajhul),                        // يُوعَدُ
                    .mithalYa: FormIPresentStems(
                        // The yāʾ never drops: it takes whatever ḥaraka it is given.
                        mudariMalum: .sound(salim.mudariMalum),                   // يَيْقَنُ يَيْقُظُ
                        // After the prefix's ḍamma the yāʾ is written as a wāw.
                        mudariMajhul: .template("و\(S)2\(F)3")),                  // يُوقَنُ
                ]))

        // The form's own prefix or ḥaraka gives the fāʾ something to lean on, so it
        // is a plain consonant and every chart is sālim's.
        case .ii:
            return .mazid(SalimGrammar.stems(for: .ii))                           // وَعَّدَ يُوَعِّدُ
        case .iii:
            return .mazid(SalimGrammar.stems(for: .iii))                          // وَاعَدَ يُوَاعِدُ
        case .v:
            return .mazid(SalimGrammar.stems(for: .v))                            // تَوَعَّدَ يَتَوَعَّدُ
        case .vi:
            return .mazid(SalimGrammar.stems(for: .vi))                           // تَوَاعَدَ يَتَوَاعَدُ
        case .vii:
            return .mazid(SalimGrammar.stems(for: .vii))                          // اِنْوَعَدَ يَنْوَعِدُ

        case .iv:
            // After a ḍamma the fāʾ is a long ū, written و whatever the root has:
            // أَيْقَنَ but يُوقِنُ, أُوقِنَ. Only the māḍī maʿlūm, after a fatḥa, keeps
            // the root's letter.
            let salim = SalimGrammar.stems(for: .iv)
            return .mazid(SalimGrammar.FormStems(
                madiMalum: salim.madiMalum,                                       // أَوْعَدَ أَيْقَنَ
                madiMajhul: .template("أ\(D)و\(S)2\(K)3"),                        // أُوعِدَ أُوقِنَ
                mudariMalum: .template("و\(S)2\(K)3"),                            // يُوعِدُ يُوقِنُ
                mudariMajhul: .template("و\(S)2\(F)3")))                          // يُوعَدُ يُوقَنُ
        case .viii:
            // The fāʾ assimilates into the tāʾ (اِوْتَعَدَ → اِتَّعَدَ, اِيتَسَرَ → اِتَّسَرَ),
            // so no row has radical 1.
            return .mazid(SalimGrammar.FormStems(
                madiMalum: .template("ا\(K)ت\(SH)\(F)2\(F)3"),                    // اِتَّعَدَ
                madiMajhul: .template("ا\(D)ت\(SH)\(D)2\(K)3"),                   // اُتُّعِدَ
                mudariMalum: .template("ت\(SH)\(F)2\(K)3"),                       // يَتَّعِدُ
                mudariMajhul: .template("ت\(SH)\(F)2\(F)3")))                     // يُتَّعَدُ
        case .x:
            // After سْتَ the fāʾ is a consonant. Only the māḍī majhūl puts a ḍamma in
            // front of it, and takes the wāw as Form IV does.
            let salim = SalimGrammar.stems(for: .x)
            return .mazid(SalimGrammar.FormStems(
                madiMalum: salim.madiMalum,                                       // اِسْتَوْعَدَ
                madiMajhul: .template("ا\(D)س\(S)ت\(D)و\(S)2\(K)3"),              // اُسْتُوعِدَ
                mudariMalum: salim.mudariMalum,                                   // يَسْتَوْعِدُ
                mudariMajhul: salim.mudariMajhul))                                // يُسْتَوْعَدُ

        case .ix:
            // Form IX has no charts in any verb type, and no mithāl root takes it.
            // CHOICE: nil, rather than naming sālim's Form IX stems, which nothing would read.
            return nil
        }
    }

    // MARK: Endings

    /// The ending a slot takes in a chart's ending set. The weak letter is the
    /// first and the endings go on the last, so every set is sālim's.
    ///
    /// Used by: MithalConjugator.
    static func ending(_ set: EndingSet, _ slot: PronounSlot) -> Affix {
        switch set {
        case .madi:       return SalimGrammar.ending(.madi, slot)
        case .mudariRaf:  return SalimGrammar.ending(.mudariRaf, slot)
        case .mudariNasb: return SalimGrammar.ending(.mudariNasb, slot)
        case .mudariJazm: return SalimGrammar.ending(.mudariJazm, slot)
        }
    }

    // MARK: Derived nouns (al-mushtaqqāt)

    /// The noun templates of a form. The fāʾ opens every one, so the ḥaraka the
    /// pattern puts in front of it decides it, by the same three rules as the
    /// stems. A row where that ḥaraka is a ḍamma or a kasra writes the letter
    /// itself, not radical 1. The sukūn on a long vowel comes off when the word is
    /// built.
    ///
    /// CHOICE: as in the stems, a noun that is sālim's names sālim's, and one that
    /// differs is written out.
    ///
    /// Used by: MithalConjugator.
    static func nounStems(for form: VerbForm) -> SalimGrammar.NounStems {
        switch form {
        case .i:
            // The masdar is samāʿī: stored per root, not built.
            return SalimGrammar.nounStems(for: .i)                                // وَاعِد مَوْعُود · يَاقِن مَيْمُون
        // II, III, V, VI and VII put a vowel on the fāʾ or a prefix in front of it,
        // so it is a plain consonant and the nouns are sālim's.
        case .ii:
            return SalimGrammar.nounStems(for: .ii)                               // مُوَعِّد مُوَعَّد تَوْعِيد
        case .iii:
            return SalimGrammar.nounStems(for: .iii)                              // مُوَاعِد مُوَاعَد مُوَاعَدَة
        case .iv:
            return SalimGrammar.NounStems(
                ismFail: "م\(D)و\(S)2\(K)3",                                      // ḍamma in front: و   مُوعِد مُوقِن
                ismMaful: "م\(D)و\(S)2\(F)3",                                     // مُوعَد مُوقَن
                masdar: "إ\(K)ي\(S)2\(F)ا3")                                      // kasra in front: ي   إِيعَاد إِيقَان
        case .v:
            return SalimGrammar.nounStems(for: .v)                                // مُتَوَعِّد مُتَوَعَّد تَوَعُّد
        case .vi:
            return SalimGrammar.nounStems(for: .vi)                               // مُتَوَاعِد مُتَوَاعَد تَوَاعُد
        case .vii:
            // The fāʾ carries the kasra itself rather than sitting sākin after one,
            // so nothing is rewritten: اِنْوِعَاد, not اِنْيِعَاد.
            return SalimGrammar.nounStems(for: .vii)                              // مُنْوَعِد اِنْوِعَاد
        case .viii:
            // The fāʾ is gone into the tāʾ, as in the stems.
            return SalimGrammar.NounStems(
                ismFail: "م\(D)ت\(SH)\(F)2\(K)3",                                 // مُتَّعِد
                ismMaful: "م\(D)ت\(SH)\(F)2\(F)3",                                // مُتَّعَد
                masdar: "ا\(K)ت\(SH)\(K)2\(F)ا3")                                 // اِتِّعَاد
        case .ix:
            // A colour or defect pattern (اِحْمَرَّ), and no mithāl root takes it. Nil
            // is the answer, not a gap.
            return SalimGrammar.NounStems(ismFail: nil, ismMaful: nil, masdar: nil)
        case .x:
            let salim = SalimGrammar.nounStems(for: .x)
            return SalimGrammar.NounStems(
                ismFail: salim.ismFail,                                           // مُسْتَوْعِد مُسْتَيْقِن
                ismMaful: salim.ismMaful,                                         // مُسْتَوْعَد
                masdar: "ا\(K)س\(S)ت\(K)ي\(S)2\(F)ا3")                            // kasra in front: ي   اِسْتِيعَاد اِسْتِيقَان
        }
    }

    /// The ism ẓarf of Form I. A wāw-first verb always has a kasra, whatever its present; a
    /// yāʾ-first one goes by its present, as a sālim verb does.
    ///
    ///     يَضَعُ → مَوْضِع      يَعِدُ → مَوْعِد      يَيْتُمُ → مَيْتَم
    ///
    /// Nil for a verb type that is not mithāl.
    ///
    /// Used by: MithalConjugator.regularIsmZarf.
    static func ismZarfStem(bab: Bab, verbType: VerbType) -> String? {
        switch verbType {
        case .mithalWaw: return "م\(F)1\(S)2\(K)3"
        case .mithalYa:  return SalimGrammar.ismZarfStem(bab: bab)
        default:         return nil
        }
    }
}
