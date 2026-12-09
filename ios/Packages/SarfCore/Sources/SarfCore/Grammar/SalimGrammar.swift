// The sālim tables: the stems, the endings and the derived-noun stems.
//
// Written one row to a line, in the order of salim-grammar.js, so each row
// reads against it. F D K S SH are the five marks under the JS's names.

private let F = Mark.fatha
private let D = Mark.damma
private let K = Mark.kasra
private let S = Mark.sukun
private let SH = Mark.shadda

/// The sālim tables. The other verb types start from these and change what
/// differs, so they are read against them.
///
///     stems(for: .ii).madiMalum   →   1 fatḥa 2 shadda fatḥa 3     (عَلَّمَ before the ending)
///     ending(.madi, .p3mp)        →   ḍamma then وا                (كَتَبُوا)
///
/// Used by: SalimConjugator.
enum SalimGrammar {
    // MARK: Stems

    /// The stems of a form. One stem per chart family, because the pattern (not
    /// the ending) is what the chart changes. Moods, which change only the
    /// endings, are not here.
    static func stems(for form: VerbForm) -> VerbFormStems {
        switch form {
        case .i:
            // Read each bāb against its stem: `ia` shows kasra on the ʿayn in the
            // māḍī and fatḥa in the muḍāriʿ.
            return VerbFormStems(
                madiMalum: .perBab([
                    .au: "1\(F)2\(F)3",
                    .ai: "1\(F)2\(F)3",
                    .aa: "1\(F)2\(F)3",
                    .ia: "1\(F)2\(K)3",
                    .uu: "1\(F)2\(D)3",
                    .ii: "1\(F)2\(K)3",
                ]),
                madiMajhul: .template("1\(D)2\(K)3"),
                mudariMalum: .perBab([
                    .au: "1\(S)2\(D)3",
                    .ai: "1\(S)2\(K)3",
                    .aa: "1\(S)2\(F)3",
                    .ia: "1\(S)2\(F)3",
                    .uu: "1\(S)2\(D)3",
                    .ii: "1\(S)2\(K)3",
                ]),
                mudariMajhul: .template("1\(S)2\(F)3"))
        case .ii:
            return VerbFormStems(
                madiMalum: .template("1\(F)2\(SH)\(F)3"),
                madiMajhul: .template("1\(D)2\(SH)\(K)3"),
                mudariMalum: .template("1\(F)2\(SH)\(K)3"),
                mudariMajhul: .template("1\(F)2\(SH)\(F)3"))
        case .iii:
            return VerbFormStems(
                madiMalum: .template("1\(F)ا2\(F)3"),
                madiMajhul: .template("1\(D)و2\(K)3"),
                mudariMalum: .template("1\(F)ا2\(K)3"),
                mudariMajhul: .template("1\(F)ا2\(F)3"))
        case .iv:
            return VerbFormStems(
                madiMalum: .template("أ\(F)1\(S)2\(F)3"),
                madiMajhul: .template("أ\(D)1\(S)2\(K)3"),
                mudariMalum: .template("1\(S)2\(K)3"),
                mudariMajhul: .template("1\(S)2\(F)3"))
        case .v:
            return VerbFormStems(
                madiMalum: .template("ت\(F)1\(F)2\(SH)\(F)3"),
                madiMajhul: .template("ت\(D)1\(D)2\(SH)\(K)3"),
                mudariMalum: .template("ت\(F)1\(F)2\(SH)\(F)3"),
                mudariMajhul: .template("ت\(F)1\(F)2\(SH)\(F)3"))
        case .vi:
            return VerbFormStems(
                madiMalum: .template("ت\(F)1\(F)ا2\(F)3"),
                madiMajhul: .template("ت\(D)1\(D)و2\(K)3"),
                mudariMalum: .template("ت\(F)1\(F)ا2\(F)3"),
                mudariMajhul: .template("ت\(F)1\(F)ا2\(F)3"))
        case .vii:
            // Lāzim: no passive.
            return VerbFormStems(
                madiMalum: .template("ا\(K)ن\(S)1\(F)2\(F)3"),
                madiMajhul: .noChart,
                mudariMalum: .template("ن\(S)1\(F)2\(K)3"),
                mudariMajhul: .noChart)
        case .viii:
            return VerbFormStems(
                madiMalum: .template("ا\(K)1\(S)ت\(F)2\(F)3"),
                madiMajhul: .template("ا\(D)1\(S)ت\(D)2\(K)3"),
                mudariMalum: .template("1\(S)ت\(F)2\(K)3"),
                mudariMajhul: .template("1\(S)ت\(F)2\(F)3"))
        case .ix:
            // Recognition only (the shadda does not unfold): display stems for the
            // citation, and no charts.
            return VerbFormStems(
                madiMalum: .template("ا\(K)1\(S)2\(F)3\(SH)"),
                madiMajhul: .noChart,
                mudariMalum: .template("1\(S)2\(F)3\(SH)"),
                mudariMajhul: .noChart)
        case .x:
            return VerbFormStems(
                madiMalum: .template("ا\(K)س\(S)ت\(F)1\(S)2\(F)3"),
                madiMajhul: .template("ا\(D)س\(S)ت\(D)1\(S)2\(K)3"),
                mudariMalum: .template("س\(S)ت\(F)1\(S)2\(K)3"),
                mudariMajhul: .template("س\(S)ت\(F)1\(S)2\(F)3"))
        }
    }

    // MARK: Endings

    /// The ending a slot takes in a chart's ending set: the mark on the last
    /// radical, then the letters that follow.
    ///
    /// A switch with no default, so a slot can't be left out of a set.
    static func ending(_ set: EndingSet, _ slot: PronounSlot) -> Affix {
        switch set {
        case .madi:       return madiEnding(slot)
        case .mudariRaf:  return mudariRafEnding(slot)
        case .mudariNasb: return mudariNasbEnding(slot)
        case .mudariJazm: return mudariJazmEnding(slot)
        }
    }

    private static func madiEnding(_ slot: PronounSlot) -> Affix {
        switch slot {
        case .p3ms: return Affix(.vowel(.fatha), "")
        case .p3md: return Affix(.vowel(.fatha), "ا")
        case .p3mp: return Affix(.vowel(.damma), "وا")
        case .p3fs: return Affix(.vowel(.fatha), "ت\(S)")
        case .p3fd: return Affix(.vowel(.fatha), "ت\(F)ا")
        case .p3fp: return Affix(.sukun, "ن\(F)")
        // 2mp's mīm is bare on purpose (تُم, no sukūn): the mīm of the plural
        // takes a sukūn only in pause.
        case .p2ms: return Affix(.sukun, "ت\(F)")
        case .p2md: return Affix(.sukun, "ت\(D)م\(F)ا")
        case .p2mp: return Affix(.sukun, "ت\(D)م")
        case .p2fs: return Affix(.sukun, "ت\(K)")
        case .p2fd: return Affix(.sukun, "ت\(D)م\(F)ا")
        case .p2fp: return Affix(.sukun, "ت\(D)ن\(SH)\(F)")
        case .p1s:  return Affix(.sukun, "ت\(D)")
        case .p1p:  return Affix(.sukun, "ن\(F)ا")
        }
    }

    private static func mudariRafEnding(_ slot: PronounSlot) -> Affix {
        switch slot {
        case .p3ms: return Affix(.vowel(.damma), "")
        case .p3md: return Affix(.vowel(.fatha), "ان\(K)")
        case .p3mp: return Affix(.vowel(.damma), "ون\(F)")
        case .p3fs: return Affix(.vowel(.damma), "")
        case .p3fd: return Affix(.vowel(.fatha), "ان\(K)")
        case .p3fp: return Affix(.sukun, "ن\(F)")
        case .p2ms: return Affix(.vowel(.damma), "")
        case .p2md: return Affix(.vowel(.fatha), "ان\(K)")
        case .p2mp: return Affix(.vowel(.damma), "ون\(F)")
        case .p2fs: return Affix(.vowel(.kasra), "ين\(F)")
        case .p2fd: return Affix(.vowel(.fatha), "ان\(K)")
        case .p2fp: return Affix(.sukun, "ن\(F)")
        case .p1s:  return Affix(.vowel(.damma), "")
        case .p1p:  return Affix(.vowel(.damma), "")
        }
    }

    // The manṣūb and the majzūm differ only in the five rows with nothing after
    // the last radical (he, she, you (m), I, we). The rest are the same.
    private static func mudariNasbEnding(_ slot: PronounSlot) -> Affix {
        switch slot {
        case .p3ms: return Affix(.vowel(.fatha), "")
        case .p3md: return Affix(.vowel(.fatha), "ا")
        case .p3mp: return Affix(.vowel(.damma), "وا")
        case .p3fs: return Affix(.vowel(.fatha), "")
        case .p3fd: return Affix(.vowel(.fatha), "ا")
        case .p3fp: return Affix(.sukun, "ن\(F)")
        case .p2ms: return Affix(.vowel(.fatha), "")
        case .p2md: return Affix(.vowel(.fatha), "ا")
        case .p2mp: return Affix(.vowel(.damma), "وا")
        case .p2fs: return Affix(.vowel(.kasra), "ي")
        case .p2fd: return Affix(.vowel(.fatha), "ا")
        case .p2fp: return Affix(.sukun, "ن\(F)")
        case .p1s:  return Affix(.vowel(.fatha), "")
        case .p1p:  return Affix(.vowel(.fatha), "")
        }
    }

    private static func mudariJazmEnding(_ slot: PronounSlot) -> Affix {
        switch slot {
        case .p3ms: return Affix(.sukun, "")
        case .p3md: return Affix(.vowel(.fatha), "ا")
        case .p3mp: return Affix(.vowel(.damma), "وا")
        case .p3fs: return Affix(.sukun, "")
        case .p3fd: return Affix(.vowel(.fatha), "ا")
        case .p3fp: return Affix(.sukun, "ن\(F)")
        case .p2ms: return Affix(.sukun, "")
        case .p2md: return Affix(.vowel(.fatha), "ا")
        case .p2mp: return Affix(.vowel(.damma), "وا")
        case .p2fs: return Affix(.vowel(.kasra), "ي")
        case .p2fd: return Affix(.vowel(.fatha), "ا")
        case .p2fp: return Affix(.sukun, "ن\(F)")
        case .p1s:  return Affix(.sukun, "")
        case .p1p:  return Affix(.sukun, "")
        }
    }

    // MARK: Derived nouns (al-mushtaqqāt)

    /// The noun templates of a form. The facts a form's nouns share across verb
    /// types (whether it has a passive) are not here.
    static func nounStems(for form: VerbForm) -> UniformNounStems {
        switch form {
        case .i:
            // The masdar of Form I is samāʿī: it is stored per root, not built.
            return UniformNounStems(
                ismFail: "1\(F)ا2\(K)3",
                ismMaful: "م\(F)1\(S)2\(D)و3",
                masdar: nil)
        case .ii:
            return UniformNounStems(
                ismFail: "م\(D)1\(F)2\(SH)\(K)3",
                ismMaful: "م\(D)1\(F)2\(SH)\(F)3",
                masdar: "ت\(F)1\(S)2\(K)ي3")
        case .iii:
            return UniformNounStems(
                ismFail: "م\(D)1\(F)ا2\(K)3",
                ismMaful: "م\(D)1\(F)ا2\(F)3",
                masdar: "م\(D)1\(F)ا2\(F)3\(F)ة")
        case .iv:
            return UniformNounStems(
                ismFail: "م\(D)1\(S)2\(K)3",
                ismMaful: "م\(D)1\(S)2\(F)3",
                masdar: "إ\(K)1\(S)2\(F)ا3")
        case .v:
            return UniformNounStems(
                ismFail: "م\(D)ت\(F)1\(F)2\(SH)\(K)3",
                ismMaful: "م\(D)ت\(F)1\(F)2\(SH)\(F)3",
                masdar: "ت\(F)1\(F)2\(SH)\(D)3")
        case .vi:
            return UniformNounStems(
                ismFail: "م\(D)ت\(F)1\(F)ا2\(K)3",
                ismMaful: "م\(D)ت\(F)1\(F)ا2\(F)3",
                masdar: "ت\(F)1\(F)ا2\(D)3")
        case .vii:
            // Lāzim: nothing is done to the object, so no ism mafʿūl.
            return UniformNounStems(
                ismFail: "م\(D)ن\(S)1\(F)2\(K)3",
                ismMaful: nil,
                masdar: "ا\(K)ن\(S)1\(K)2\(F)ا3")
        case .viii:
            return UniformNounStems(
                ismFail: "م\(D)1\(S)ت\(F)2\(K)3",
                ismMaful: "م\(D)1\(S)ت\(F)2\(F)3",
                masdar: "ا\(K)1\(S)ت\(K)2\(F)ا3")
        case .ix:
            return UniformNounStems(
                ismFail: "م\(D)1\(S)2\(F)3\(SH)",
                ismMaful: nil,
                masdar: "ا\(K)1\(S)2\(K)3\(F)ا3")
        case .x:
            return UniformNounStems(
                ismFail: "م\(D)س\(S)ت\(F)1\(S)2\(K)3",
                ismMaful: "م\(D)س\(S)ت\(F)1\(S)2\(F)3",
                masdar: "ا\(K)س\(S)ت\(K)1\(S)2\(F)ا3")
        }
    }
}
