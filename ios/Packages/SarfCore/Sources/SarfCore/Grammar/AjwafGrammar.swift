// The ajwaf tables: the stems, the endings and the derived-noun stems.
//
// Written one row to a line, in the order of ajwaf-grammar.js, so each row
// reads against it. F D K S SH are the five marks under the JS's names.

private let F = Mark.fatha
private let D = Mark.damma
private let K = Mark.kasra
private let S = Mark.sukun
private let SH = Mark.shadda

/// The ajwaf tables. The ʿayn is و or ي. Where it stays it is written as the long
/// vowel of the ḥaraka before it; where the last radical is sākin, it drops.
///
///     stems(for: .i), bāb au   past     قَال  /  قُل      (قَالَ, قُلْتُ)
///                              present  قُول  /  قُل      (يَقُولُ, يَقُلْ)
///
/// Used by: AjwafConjugator.
enum AjwafGrammar {
    /// A past stem in its two shapes. Before a sākin ending the ʿayn stays, as a
    /// long vowel; before a mutaḥarrik one it drops.
    ///
    ///     sakin        قَال   →   قَالَ  قَالُوا
    ///     mutaharrik   قُل    →   قُلْتُ  قُلْنَ
    ///
    /// CHOICE: a type of its own, its two shapes named for the ending class that
    /// picks them, rather than one long/short pair shared with MudariStems.
    ///
    /// Used by: FormIStems, ContractingMazidStems, AjwafConjugator (to pick one).
    struct MadiStems: Sendable {
        let sakin: String
        let mutaharrik: String
    }

    /// A present or command stem in its two shapes. The long vowel stays unless
    /// the ending puts a sukūn on the last radical, where two sākin letters
    /// would meet.
    ///
    ///     withoutSukun   قُول   →   يَقُولُ  يَقُولَا
    ///     withSukun      قُل    →   يَقُلْ  يَقُلْنَ  قُلْ
    ///
    /// CHOICE: a type of its own, its two shapes named for the sukūn that picks
    /// them, rather than one long/short pair shared with MadiStems.
    ///
    /// Used by: FormIStems, ContractingMazidStems, AjwafConjugator (to pick one).
    struct MudariStems: Sendable {
        let withoutSukun: String
        let withSukun: String
    }

    /// Form I's stems. The maʿlūm differs by bāb; the majhūl is one pattern for
    /// every bāb.
    ///
    /// Used by: FormStemShape.formI.
    struct FormIStems: Sendable {
        let madiMalum: [Bab: MadiStems]
        let madiMajhul: MadiStems
        let mudariMalum: [Bab: MudariStems]
        let mudariMajhul: MudariStems
    }

    /// The stems of a mazīd form that contracts: the same two shapes as Form I,
    /// with no bāb. A form with no passive has no passive stems.
    ///
    /// Used by: FormStemShape.contractingMazid, for IV, VII, VIII and X.
    struct ContractingMazidStems: Sendable {
        let madiMalum: MadiStems
        let madiMajhul: MadiStems?
        let mudariMalum: MudariStems
        let mudariMajhul: MudariStems?
    }

    /// How one form's stems behave, with the stems: the sālim ones where nothing
    /// contracts, Form I's by bāb, or a contracting mazīd form's.
    ///
    /// CHOICE: the table says which shape a form has, so the conjugator keeps no
    /// list of the sound forms and no check for Form I.
    ///
    /// Used by: stems(for:), AjwafConjugator.
    enum FormStemShape: Sendable {
        /// The ʿayn is a plain consonant: doubled in II and V (قَوَّمَ تَقَوَّمَ),
        /// after an alif in III and VI (قَاوَمَ تَقَاوَمَ). Nothing contracts, so
        /// the sālim stems are the answer.
        case sound(SalimGrammar.FormStems)
        case formI(FormIStems)
        case contractingMazid(ContractingMazidStems)
    }

    // MARK: Stems

    /// The stems of a form, or nil for Form IX. The command reads the muḍāriʿ
    /// maʿlūm stems, as in every verb type.
    ///
    /// CHOICE: the cases run in the order of ajwaf-grammar.js (I, the sound forms,
    /// then the contracting ones), not VerbForm's, so each reads against its row.
    ///
    /// Used by: AjwafConjugator.
    static func stems(for form: VerbForm) -> FormStemShape? {
        switch form {
        case .i:
            // Only these three abwāb have stems, so a root recorded in another
            // gets no word, not a guessed one. Where the ʿayn drops, the fāʾ's
            // vowel depends on the bāb.
            return .formI(FormIStems(
                madiMalum: [
                    .au: MadiStems(sakin: "1\(F)ا3", mutaharrik: "1\(D)3"),       // قَالَ يَقُولُ
                    .ai: MadiStems(sakin: "1\(F)ا3", mutaharrik: "1\(K)3"),       // سَارَ يَسِيرُ
                    .aa: MadiStems(sakin: "1\(F)ا3", mutaharrik: "1\(K)3"),       // خَافَ يَخَافُ
                ],
                // One pattern for every bāb. In ai and aa the mutaḥarrik past is
                // the maʿlūm's word too (خِفْتُ).
                madiMajhul: MadiStems(sakin: "1\(K)ي3", mutaharrik: "1\(K)3"),     // قِيلَ قِلْتُ
                mudariMalum: [
                    .au: MudariStems(withoutSukun: "1\(D)و3", withSukun: "1\(D)3"),
                    .ai: MudariStems(withoutSukun: "1\(K)ي3", withSukun: "1\(K)3"),
                    .aa: MudariStems(withoutSukun: "1\(F)ا3", withSukun: "1\(F)3"),
                ],
                mudariMajhul: MudariStems(withoutSukun: "1\(F)ا3", withSukun: "1\(F)3")))
        // CHOICE: the four sound forms name the sālim stems, one line each, rather
        // than writing them out again.
        case .ii:
            return .sound(SalimGrammar.stems(for: .ii))
        case .iii:
            return .sound(SalimGrammar.stems(for: .iii))
        case .v:
            return .sound(SalimGrammar.stems(for: .v))
        case .vi:
            return .sound(SalimGrammar.stems(for: .vi))
        case .iv:
            return .contractingMazid(ContractingMazidStems(
                madiMalum: MadiStems(sakin: "أ\(F)1\(F)ا3", mutaharrik: "أ\(F)1\(F)3"),           // أَقَامَ أَقَمْتُ
                madiMajhul: MadiStems(sakin: "أ\(D)1\(K)ي3", mutaharrik: "أ\(D)1\(K)3"),          // أُقِيمَ أُقِمْتُ
                mudariMalum: MudariStems(withoutSukun: "1\(K)ي3", withSukun: "1\(K)3"),           // يُقِيمُ يُقِمْنَ أَقِمْ
                mudariMajhul: MudariStems(withoutSukun: "1\(F)ا3", withSukun: "1\(F)3")))         // يُقَامُ يُقَمْنَ
        case .vii:
            // Lāzim: no passive.
            return .contractingMazid(ContractingMazidStems(
                madiMalum: MadiStems(sakin: "ا\(K)ن\(S)1\(F)ا3", mutaharrik: "ا\(K)ن\(S)1\(F)3"), // اِنْقَادَ اِنْقَدْتُ
                madiMajhul: nil,
                mudariMalum: MudariStems(withoutSukun: "ن\(S)1\(F)ا3", withSukun: "ن\(S)1\(F)3"),  // يَنْقَادُ يَنْقَدْنَ
                mudariMajhul: nil))
        case .viii:
            return .contractingMazid(ContractingMazidStems(
                madiMalum: MadiStems(sakin: "ا\(K)1\(S)ت\(F)ا3", mutaharrik: "ا\(K)1\(S)ت\(F)3"),   // اِخْتَارَ اِخْتَرْتُ
                madiMajhul: MadiStems(sakin: "ا\(D)1\(S)ت\(K)ي3", mutaharrik: "ا\(D)1\(S)ت\(K)3"),  // اُخْتِيرَ اُخْتِرْتُ
                mudariMalum: MudariStems(withoutSukun: "1\(S)ت\(F)ا3", withSukun: "1\(S)ت\(F)3"),  // يَخْتَارُ يَخْتَرْنَ
                mudariMajhul: MudariStems(withoutSukun: "1\(S)ت\(F)ا3", withSukun: "1\(S)ت\(F)3"))) // يُخْتَارُ
        case .x:
            return .contractingMazid(ContractingMazidStems(
                madiMalum: MadiStems(sakin: "ا\(K)س\(S)ت\(F)1\(F)ا3", mutaharrik: "ا\(K)س\(S)ت\(F)1\(F)3"),   // اِسْتَقَامَ اِسْتَقَمْتُ
                madiMajhul: MadiStems(sakin: "ا\(D)س\(S)ت\(D)1\(K)ي3", mutaharrik: "ا\(D)س\(S)ت\(D)1\(K)3"),  // اُسْتُقِيمَ اُسْتُقِمْتُ
                mudariMalum: MudariStems(withoutSukun: "س\(S)ت\(F)1\(K)ي3", withSukun: "س\(S)ت\(F)1\(K)3"),  // يَسْتَقِيمُ يَسْتَقِمْنَ
                mudariMajhul: MudariStems(withoutSukun: "س\(S)ت\(F)1\(F)ا3", withSukun: "س\(S)ت\(F)1\(F)3"))) // يُسْتَقَامُ
        case .ix:
            // Form IX has no charts in any verb type.
            // CHOICE: nil, rather than naming sālim's Form IX stems, which nothing would read.
            return nil
        }
    }

    // MARK: Endings

    /// The ending a slot takes in a chart's ending set. The ajwaf takes the sālim
    /// endings in every set: what changes is the stem in front of them.
    ///
    /// CHOICE: each set names the sālim one, as a row, rather than writing the
    /// 56 endings out again.
    ///
    /// Used by: AjwafConjugator.
    static func ending(_ set: EndingSet, _ slot: PronounSlot) -> Affix {
        switch set {
        case .madi:       return SalimGrammar.ending(.madi, slot)
        case .mudariRaf:  return SalimGrammar.ending(.mudariRaf, slot)
        case .mudariNasb: return SalimGrammar.ending(.mudariNasb, slot)
        case .mudariJazm: return SalimGrammar.ending(.mudariJazm, slot)
        }
    }

    // MARK: Derived nouns (al-mushtaqqāt)

    /// A noun template: one for every hollow root, or one per verb type where the
    /// weak letter itself shows.
    ///
    ///     template      قَائِل  بَائِع      the same shape for و and ي
    ///     perVerbType   مَقُول  مَبِيع      ḍamma before a و, kasra before a ي
    ///
    /// Used by: NounStems, AjwafConjugator.
    enum NounStem: Sendable {
        case template(String)
        case perVerbType([VerbType: String])
    }

    /// The three noun templates of one form. A noun the form doesn't have is nil.
    ///
    /// Used by: nounStems(for:), AjwafConjugator.
    struct NounStems: Sendable {
        let ismFail: NounStem?
        let ismMaful: NounStem?
        let masdar: NounStem?

        subscript(type: DerivedNounType) -> NounStem? {
            switch type {
            case .ismFail:  return ismFail
            case .ismMaful: return ismMaful
            case .masdar:   return masdar
            // Neither is one of these templates: ism ẓarf goes by the bāb, and ism āla is stored.
            case .ismZarf, .ismAla: return nil
            }
        }
    }

    /// The noun templates of a form. The ʿayn is the middle letter, so what a
    /// pattern puts on either side of it decides it, and radical 2 is missing from
    /// nearly every template:
    ///   - between an alif and a kasra it becomes a hamza: قَائِل بَائِع
    ///   - where it can be a long vowel, it is the one its ḥaraka asks for: مُقِيم مُقَام
    ///   - إِفْعَال and اِسْتِفْعَال can't hold it, so it drops and a tāʾ marbūṭa
    ///     stands in: إِقَامَة, not إِقْوَام
    ///
    /// II, III, V and VI keep the ʿayn as a plain consonant, so theirs are the sound
    /// shapes.
    ///
    /// Used by: AjwafConjugator.
    static func nounStems(for form: VerbForm) -> NounStems {
        switch form {
        case .i:
            // CHOICE: the ism mafʿūl says it is per verb type in the table, so the
            // conjugator need not know which entry is.
            return NounStems(
                ismFail: .template("1\(F)ائ\(K)3"),                          // قَائِل بَائِع
                ismMaful: .perVerbType([
                    .ajwafWaw: "م\(F)1\(D)و3",                                // مَقُول مَخُوف
                    .ajwafYa: "م\(F)1\(K)ي3",                                 // مَبِيع مَهِيب
                ]),
                // Samāʿī: stored per root, not built.
                masdar: nil)
        case .ii:
            return NounStems(
                ismFail: .template("م\(D)1\(F)2\(SH)\(K)3"),                 // مُقَوِّم مُخَوِّف
                ismMaful: .template("م\(D)1\(F)2\(SH)\(F)3"),                // مُقَوَّم
                masdar: .template("ت\(F)1\(S)2\(K)ي3"))                      // تَقْوِيم تَخْوِيف
        case .iii:
            return NounStems(
                ismFail: .template("م\(D)1\(F)ا2\(K)3"),                     // مُقَاوِم مُبَايِع
                ismMaful: .template("م\(D)1\(F)ا2\(F)3"),                    // مُقَاوَم
                masdar: .template("م\(D)1\(F)ا2\(F)3\(F)ة"))                 // مُقَاوَمَة مُبَايَعَة
        case .iv:
            return NounStems(
                ismFail: .template("م\(D)1\(K)ي3"),                          // مُقِيم مُنِيل
                ismMaful: .template("م\(D)1\(F)ا3"),                         // مُقَام مُنَال
                masdar: .template("إ\(K)1\(F)ا3\(F)ة"))                      // إِقَامَة إِنَالَة
        case .v:
            return NounStems(
                ismFail: .template("م\(D)ت\(F)1\(F)2\(SH)\(K)3"),            // مُتَخَوِّف مُتَهَيِّب
                ismMaful: .template("م\(D)ت\(F)1\(F)2\(SH)\(F)3"),           // مُتَخَوَّف
                masdar: .template("ت\(F)1\(F)2\(SH)\(D)3"))                  // تَخَوُّف تَهَيُّب
        case .vi:
            return NounStems(
                ismFail: .template("م\(D)ت\(F)1\(F)ا2\(K)3"),                // مُتَزَاوِر مُتَبَايِع
                ismMaful: .template("م\(D)ت\(F)1\(F)ا2\(F)3"),               // مُتَبَايَع
                masdar: .template("ت\(F)1\(F)ا2\(D)3"))                      // تَزَاوُر تَبَايُع
        case .vii:
            return NounStems(
                ismFail: .template("م\(D)ن\(S)1\(F)ا3"),                     // مُنْقَاد
                // Lāzim: nothing is done to the object, so no ism mafʿūl.
                ismMaful: nil,
                // The kasra of اِنْفِعَال can't carry an alif, so the ʿayn is a yāʾ here.
                masdar: .template("ا\(K)ن\(S)1\(K)ي\(F)ا3"))                 // اِنْقِيَاد اِنْبِيَاع
        case .viii:
            // The fāʿil and the mafʿūl are the same word: the alif swallows the
            // vowel that would tell them apart.
            return NounStems(
                ismFail: .template("م\(D)1\(S)ت\(F)ا3"),                     // مُخْتَار مُبْتَاع
                ismMaful: .template("م\(D)1\(S)ت\(F)ا3"),                    // مُخْتَار مُبْتَاع
                masdar: .template("ا\(K)1\(S)ت\(K)ي\(F)ا3"))                 // اِخْتِيَار اِبْتِيَاع
        case .ix:
            // A colour or defect pattern (اِحْمَرَّ), which needs a sound ʿayn. Nil
            // is the answer, not a gap.
            return NounStems(ismFail: nil, ismMaful: nil, masdar: nil)
        case .x:
            return NounStems(
                ismFail: .template("م\(D)س\(S)ت\(F)1\(K)ي3"),                // مُسْتَقِيم
                ismMaful: .template("م\(D)س\(S)ت\(F)1\(F)ا3"),               // مُسْتَقَام
                masdar: .template("ا\(K)س\(S)ت\(K)1\(F)ا3\(F)ة"))            // اِسْتِقَامَة
        }
    }

    /// The ism ẓarf of Form I, the ʿayn a long vowel: a yāʾ where the present has one, an alif
    /// everywhere else.
    ///
    ///     يَبِيتُ → مَبِيت      يَكُونُ → مَكَان      يَنَامُ → مَنَام
    ///
    /// Used by: AjwafConjugator.regularIsmZarf.
    static func ismZarfStem(bab: Bab) -> String {
        switch bab.mudariVowel {
        case .kasra:         return "م\(F)1\(K)ي3"
        case .fatha, .damma: return "م\(F)1\(F)ا3"
        }
    }
}
