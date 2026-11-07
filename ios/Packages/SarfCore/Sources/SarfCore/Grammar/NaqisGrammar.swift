// The nāqiṣ stem tables, and the two small tables the conjugator reads beside them.
//
// Written one row to a line, Form I to Form X, so each row reads against a paper chart. F D K S SH
// are the five marks. The endings are in NaqisGrammar+Endings.swift, the nouns in
// NaqisGrammar+Nouns.swift.
//
// CHOICE: split by group of tables (the stems with their two small tables, the endings, the
// nouns), not Form I apart from the mazīd forms, so `stems(for:)` stays one switch.

private let F = Mark.fatha
private let D = Mark.damma
private let K = Mark.kasra
private let S = Mark.sukun
private let SH = Mark.shadda

/// The nāqiṣ tables. The lām is و or ي, the very letter the endings attach to, so what it does
/// depends on the ḥaraka in front of it:
///
///     fatḥa on the ʿayn   رَمَى  رَمَيْتُ  رَمَوْا      a consonant, or dropped
///     kasra on the ʿayn   رَضِيَ  رَضِيتُ  رَضُوا      a yāʾ, dropped only before the plural wāw
///
/// Used by: NaqisConjugator.
enum NaqisGrammar {
    /// A past chart's stems, in one of two shapes named for the vowel on the ʿayn.
    ///
    ///     fathaAyn   regular رَمَي (رَمَى رَمَيْتُ)    dropping رَمَ (رَمَوْا رَمَتْ رَمَتَا)
    ///     kasraAyn   regular رَضِي (رَضِيَ رَضِيتُ)    thirdMascPlural رَضُ (رَضُوا)
    ///
    /// CHOICE: the stem says which shape it has, so the conjugator reads the shape off the stem,
    /// not off the voice and the bāb. A bāb on a mazīd form, which no root has, can't change it.
    ///
    /// Used by: FormIStems, MazidStems, NaqisConjugator.conjugate.
    enum MadiStems: Sendable {
        /// A fatḥa on the ʿayn: Form I's bābs au, ai and aa, and every mazīd maʿlūm. The lām
        /// drops in the slots `droppingSlotsMadi` names.
        case fathaAyn(regular: String, dropping: String)
        /// A kasra on the ʿayn: bāb ia, and every passive. The kasra keeps the yāʾ sayable, so it
        /// stays, except before the 3mp wāw, where the kasra turns to a ḍamma.
        case kasraAyn(regular: String, thirdMascPlural: String)
    }

    /// A present chart's stems, which the command reads too: the regular one, and one for each of
    /// the two kinds of slot in `droppingSlotsMudari`, where the ending brings its own yāʾ or wāw.
    /// The ʿayn's ḥaraka before a yāʾ is not the one before a wāw.
    ///
    ///     regular يَرْمِي     femSingular تَرْمِينَ     mascPlural يَرْمُونَ
    ///
    /// Used by: FormIStems, MazidStems, NaqisConjugator.conjugate.
    struct MudariStems: Sendable {
        let regular: String
        let femSingular: String
        let mascPlural: String
    }

    /// Form I's stems. The bāb sets the ʿayn's vowel, which decides what the lām does, so the
    /// maʿlūm is one row per bāb. The majhūl is one pattern for every bāb.
    ///
    /// Used by: FormStemShape.formI.
    struct FormIStems: Sendable {
        let madiMalum: [Bab: MadiStems]
        let madiMajhul: MadiStems
        let mudariMalum: [Bab: MudariStems]
        let mudariMajhul: MudariStems
    }

    /// A mazīd form's stems. The form fixes the ʿayn's ḥaraka, so there is no bāb. A form with no
    /// passive has no passive stems.
    ///
    /// Used by: FormStemShape.mazid.
    struct MazidStems: Sendable {
        let madiMalum: MadiStems
        let madiMajhul: MadiStems?
        let mudariMalum: MudariStems
        let mudariMajhul: MudariStems?
    }

    /// One form's stems: Form I's, by bāb, or a mazīd form's.
    ///
    /// CHOICE: the table says which a form has, so the conjugator finds the bāb layer by the shape,
    /// not by a check for Form I.
    ///
    /// Used by: stems(for:), NaqisConjugator.
    enum FormStemShape: Sendable {
        case formI(FormIStems)
        case mazid(MazidStems)
    }

    // MARK: Stems

    /// The stems of a form, or nil for Form IX. The command reads the muḍāriʿ maʿlūm stems, as in
    /// every verb type.
    ///
    /// Not one mazīd template writes radical 3: each writes a yāʾ. A wāw that falls fourth or later
    /// after a fatḥa becomes a yāʾ, and no mazīd form is shorter than four letters, so دعو's mazīd is
    /// built like قضي's: تَدَاعَى تَدَاعَيْتُ, not تَدَاعَا تَدَاعَوْتُ.
    ///
    /// Used by: NaqisConjugator.
    static func stems(for form: VerbForm) -> FormStemShape? {
        switch form {
        case .i:
            return .formI(FormIStems(
                madiMalum: [
                    .au: .fathaAyn(regular: "1\(F)2\(F)3", dropping: "1\(F)2\(F)"),          // دَعَا دَعَوْا
                    .ai: .fathaAyn(regular: "1\(F)2\(F)3", dropping: "1\(F)2\(F)"),          // رَمَى رَمَوْا
                    .aa: .fathaAyn(regular: "1\(F)2\(F)3", dropping: "1\(F)2\(F)"),          // سَعَى سَعَوْا
                    // Before the 3mp wāw the kasra turns to a ḍamma, to suit the wāw.
                    .ia: .kasraAyn(regular: "1\(F)2\(K)3", thirdMascPlural: "1\(F)2\(D)"),   // رَضِيَ رَضُوا
                ],
                // The majhūl's kasra is bāb ia's, and its lām is always a yāʾ: دُعِيَ.
                madiMajhul: .kasraAyn(
                    regular: "1\(D)2\(K)ي",                           // رُمِيَ
                    thirdMascPlural: "1\(D)2\(D)"),                   // رُمُوا
                mudariMalum: [
                    .au: MudariStems(
                        regular: "1\(S)2\(D)3",                       // يَدْعُو
                        femSingular: "1\(S)2\(K)",                    // تَدْعِينَ
                        mascPlural: "1\(S)2\(D)"),                    // يَدْعُونَ
                    .ai: MudariStems(
                        regular: "1\(S)2\(K)3",                       // يَرْمِي
                        femSingular: "1\(S)2\(K)",                    // تَرْمِينَ
                        mascPlural: "1\(S)2\(D)"),                    // يَرْمُونَ
                    // A fatḥa on the ʿayn: one shape for both dropping slots.
                    .aa: MudariStems(
                        regular: "1\(S)2\(F)3",                       // يَسْعَى
                        femSingular: "1\(S)2\(F)",                    // تَسْعَيْنَ
                        mascPlural: "1\(S)2\(F)"),                    // يَسْعَوْنَ
                    .ia: MudariStems(
                        regular: "1\(S)2\(F)3",                       // يَرْضَى
                        femSingular: "1\(S)2\(F)",                    // تَرْضَيْنَ
                        mascPlural: "1\(S)2\(F)"),                    // يَرْضَوْنَ
                ],
                // A fatḥa on the ʿayn for every bāb, as in aa and ia.
                mudariMajhul: MudariStems(
                    regular: "1\(S)2\(F)ي",                           // يُرْمَى
                    femSingular: "1\(S)2\(F)",                        // تُرْمَيْنَ
                    mascPlural: "1\(S)2\(F)")))                       // يُرْمَوْنَ

        // The mazīd forms. Radicals 1 and 2 are plain consonants, so the letters each form adds are
        // the sālim ones.
        case .ii:
            return .mazid(MazidStems(
                madiMalum: .fathaAyn(
                    regular: "1\(F)2\(SH)\(F)ي",                      // قَضَّى
                    dropping: "1\(F)2\(SH)\(F)"),                     // قَضَّوْا · قَضَّتْ
                madiMajhul: .kasraAyn(
                    regular: "1\(D)2\(SH)\(K)ي",                      // قُضِّيَ
                    thirdMascPlural: "1\(D)2\(SH)\(D)"),              // قُضُّوا
                mudariMalum: MudariStems(
                    regular: "1\(F)2\(SH)\(K)ي",                      // يُقَضِّي
                    femSingular: "1\(F)2\(SH)\(K)",                   // تُقَضِّينَ
                    mascPlural: "1\(F)2\(SH)\(D)"),                   // يُقَضُّونَ
                mudariMajhul: MudariStems(
                    regular: "1\(F)2\(SH)\(F)ي",                      // يُقَضَّى
                    femSingular: "1\(F)2\(SH)\(F)",                   // تُقَضَّيْنَ
                    mascPlural: "1\(F)2\(SH)\(F)")))                  // يُقَضَّوْنَ
        case .iii:
            return .mazid(MazidStems(
                madiMalum: .fathaAyn(
                    regular: "1\(F)ا2\(F)ي",                          // قَاضَى
                    dropping: "1\(F)ا2\(F)"),                         // قَاضَوْا
                // The alif of فَاعَلَ becomes a wāw in the passive, as in sālim's قُوتِلَ.
                madiMajhul: .kasraAyn(
                    regular: "1\(D)و2\(K)ي",                          // قُوضِيَ
                    thirdMascPlural: "1\(D)و2\(D)"),                  // قُوضُوا
                mudariMalum: MudariStems(
                    regular: "1\(F)ا2\(K)ي",                          // يُقَاضِي
                    femSingular: "1\(F)ا2\(K)",                       // تُقَاضِينَ
                    mascPlural: "1\(F)ا2\(D)"),                       // يُقَاضُونَ
                mudariMajhul: MudariStems(
                    regular: "1\(F)ا2\(F)ي",                          // يُقَاضَى
                    femSingular: "1\(F)ا2\(F)",                       // تُقَاضَيْنَ
                    mascPlural: "1\(F)ا2\(F)")))                      // يُقَاضَوْنَ
        case .iv:
            return .mazid(MazidStems(
                madiMalum: .fathaAyn(
                    regular: "أ\(F)1\(S)2\(F)ي",                      // أَقْضَى
                    dropping: "أ\(F)1\(S)2\(F)"),                     // أَقْضَوْا
                madiMajhul: .kasraAyn(
                    regular: "أ\(D)1\(S)2\(K)ي",                      // أُقْضِيَ
                    thirdMascPlural: "أ\(D)1\(S)2\(D)"),              // أُقْضُوا
                mudariMalum: MudariStems(
                    regular: "1\(S)2\(K)ي",                           // يُقْضِي
                    femSingular: "1\(S)2\(K)",                        // تُقْضِينَ
                    mascPlural: "1\(S)2\(D)"),                        // يُقْضُونَ
                mudariMajhul: MudariStems(
                    regular: "1\(S)2\(F)ي",                           // يُقْضَى
                    femSingular: "1\(S)2\(F)",                        // تُقْضَيْنَ
                    mascPlural: "1\(S)2\(F)")))                       // يُقْضَوْنَ
        case .v:
            return .mazid(MazidStems(
                madiMalum: .fathaAyn(
                    regular: "ت\(F)1\(F)2\(SH)\(F)ي",                 // تَقَضَّى
                    dropping: "ت\(F)1\(F)2\(SH)\(F)"),                // تَقَضَّوْا
                madiMajhul: .kasraAyn(
                    regular: "ت\(D)1\(D)2\(SH)\(K)ي",                 // تُقُضِّيَ
                    thirdMascPlural: "ت\(D)1\(D)2\(SH)\(D)"),         // تُقُضُّوا
                // A fatḥa on the ʿayn: one shape for both dropping slots.
                mudariMalum: MudariStems(
                    regular: "ت\(F)1\(F)2\(SH)\(F)ي",                 // يَتَقَضَّى
                    femSingular: "ت\(F)1\(F)2\(SH)\(F)",              // تَتَقَضَّيْنَ
                    mascPlural: "ت\(F)1\(F)2\(SH)\(F)"),              // يَتَقَضَّوْنَ
                mudariMajhul: MudariStems(
                    regular: "ت\(F)1\(F)2\(SH)\(F)ي",                 // يُتَقَضَّى
                    femSingular: "ت\(F)1\(F)2\(SH)\(F)",              // تُتَقَضَّيْنَ
                    mascPlural: "ت\(F)1\(F)2\(SH)\(F)")))             // يُتَقَضَّوْنَ
        case .vi:
            return .mazid(MazidStems(
                madiMalum: .fathaAyn(
                    regular: "ت\(F)1\(F)ا2\(F)ي",                     // تَقَاضَى
                    dropping: "ت\(F)1\(F)ا2\(F)"),                    // تَقَاضَوْا · تَدَاعَتْ
                madiMajhul: .kasraAyn(
                    regular: "ت\(D)1\(D)و2\(K)ي",                     // تُقُوضِيَ
                    thirdMascPlural: "ت\(D)1\(D)و2\(D)"),             // تُقُوضُوا
                mudariMalum: MudariStems(
                    regular: "ت\(F)1\(F)ا2\(F)ي",                     // يَتَقَاضَى
                    femSingular: "ت\(F)1\(F)ا2\(F)",                  // تَتَقَاضَيْنَ
                    mascPlural: "ت\(F)1\(F)ا2\(F)"),                  // يَتَقَاضَوْنَ
                mudariMajhul: MudariStems(
                    regular: "ت\(F)1\(F)ا2\(F)ي",                     // يُتَقَاضَى
                    femSingular: "ت\(F)1\(F)ا2\(F)",                  // تُتَقَاضَيْنَ
                    mascPlural: "ت\(F)1\(F)ا2\(F)")))                 // يُتَقَاضَوْنَ
        case .vii:
            return .mazid(MazidStems(
                madiMalum: .fathaAyn(
                    regular: "ا\(K)ن\(S)1\(F)2\(F)ي",                 // اِنْقَضَى
                    dropping: "ا\(K)ن\(S)1\(F)2\(F)"),                // اِنْقَضَوْا · اِنْقَضَتْ
                // Lāzim: no passive.
                madiMajhul: nil,
                mudariMalum: MudariStems(
                    regular: "ن\(S)1\(F)2\(K)ي",                      // يَنْقَضِي
                    femSingular: "ن\(S)1\(F)2\(K)",                   // تَنْقَضِينَ
                    mascPlural: "ن\(S)1\(F)2\(D)"),                   // يَنْقَضُونَ
                mudariMajhul: nil))
        case .viii:
            return .mazid(MazidStems(
                madiMalum: .fathaAyn(
                    regular: "ا\(K)1\(S)ت\(F)2\(F)ي",                 // اِقْتَضَى
                    dropping: "ا\(K)1\(S)ت\(F)2\(F)"),                // اِقْتَضَوْا
                madiMajhul: .kasraAyn(
                    regular: "ا\(D)1\(S)ت\(D)2\(K)ي",                 // اُقْتُضِيَ
                    thirdMascPlural: "ا\(D)1\(S)ت\(D)2\(D)"),         // اُقْتُضُوا
                mudariMalum: MudariStems(
                    regular: "1\(S)ت\(F)2\(K)ي",                      // يَقْتَضِي
                    femSingular: "1\(S)ت\(F)2\(K)",                   // تَقْتَضِينَ
                    mascPlural: "1\(S)ت\(F)2\(D)"),                   // يَقْتَضُونَ
                mudariMajhul: MudariStems(
                    regular: "1\(S)ت\(F)2\(F)ي",                      // يُقْتَضَى
                    femSingular: "1\(S)ت\(F)2\(F)",                   // تُقْتَضَيْنَ
                    mascPlural: "1\(S)ت\(F)2\(F)")))                  // يُقْتَضَوْنَ
        case .ix:
            // Form IX doubles a sound lām to name a colour or defect (اِحْمَرَّ), so no nāqiṣ verb
            // takes it. Nil is the answer, not a gap.
            // CHOICE: nil, not four empty charts.
            return nil
        case .x:
            return .mazid(MazidStems(
                madiMalum: .fathaAyn(
                    regular: "ا\(K)س\(S)ت\(F)1\(S)2\(F)ي",            // اِسْتَقْضَى
                    dropping: "ا\(K)س\(S)ت\(F)1\(S)2\(F)"),           // اِسْتَقْضَوْا
                madiMajhul: .kasraAyn(
                    regular: "ا\(D)س\(S)ت\(D)1\(S)2\(K)ي",            // اُسْتُقْضِيَ
                    thirdMascPlural: "ا\(D)س\(S)ت\(D)1\(S)2\(D)"),    // اُسْتُقْضُوا
                mudariMalum: MudariStems(
                    regular: "س\(S)ت\(F)1\(S)2\(K)ي",                 // يَسْتَقْضِي
                    femSingular: "س\(S)ت\(F)1\(S)2\(K)",              // تَسْتَقْضِينَ
                    mascPlural: "س\(S)ت\(F)1\(S)2\(D)"),              // يَسْتَقْضُونَ
                mudariMajhul: MudariStems(
                    regular: "س\(S)ت\(F)1\(S)2\(F)ي",                 // يُسْتَقْضَى
                    femSingular: "س\(S)ت\(F)1\(S)2\(F)",              // تُسْتَقْضَيْنَ
                    mascPlural: "س\(S)ت\(F)1\(S)2\(F)")))             // يُسْتَقْضَوْنَ
        }
    }

    // MARK: The ʿayn of the mazīd present

    /// The ḥaraka a mazīd form puts on the ʿayn of its maʿlūm present. Form I reads it off its
    /// bāb. It decides the naṣb: a kasra leaves a real yāʾ that takes the fatḥa (لَنْ يَقْتَضِيَ), a
    /// fatḥa makes the lām an alif maqṣūra, which takes none (لَنْ يَتَقَاضَى).
    ///
    /// It reads against the stems: every kasra form's regular present stem ends kasra + ي, every
    /// fatḥa form's fatḥa + ي.
    ///
    /// Used by: NaqisConjugator, for the naṣb of a maʿlūm present.
    static func mazidMudariAyn(_ form: VerbForm) -> Haraka? {
        switch form {
        // Form I has a bāb to read it off.
        case .i:    return nil
        case .ii:   return .kasra       // يُقَضِّي
        case .iii:  return .kasra       // يُقَاضِي
        case .iv:   return .kasra       // يُقْضِي
        case .v:    return .fatha       // يَتَقَضَّى
        case .vi:   return .fatha       // يَتَقَاضَى
        case .vii:  return .kasra       // يَنْقَضِي
        case .viii: return .kasra       // يَقْتَضِي
        // No nāqiṣ verb takes Form IX.
        case .ix:   return nil
        case .x:    return .kasra       // يَسْتَقْضِي
        }
    }

    // MARK: The slots where the lām drops

    /// The past slots where a fatḥa-ʿayn lām drops: before the plural wāw, and before the
    /// feminine tāʾ.
    ///
    ///     رَمَوْا  رَمَتْ  رَمَتَا      where sālim's pattern gives رَمَيُوا  رَمَيَتْ  رَمَيَتَا
    ///
    /// Used by: NaqisConjugator.conjugate, for a `.fathaAyn` past.
    static let droppingSlotsMadi: Set<PronounSlot> = [.p3mp, .p3fs, .p3fd]

    /// The present and command slots where the lām drops: the ending brings its own wāw or yāʾ.
    ///
    ///     يَرْمُونَ  تَرْمُونَ  تَرْمِينَ
    ///
    /// Used by: NaqisConjugator.conjugate, for every present and command.
    static let droppingSlotsMudari: Set<PronounSlot> = [.p3mp, .p2mp, .p2fs]
}
