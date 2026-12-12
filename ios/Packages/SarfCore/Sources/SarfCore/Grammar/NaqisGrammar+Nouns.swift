// The nāqiṣ derived-noun templates (al-mushtaqqāt), one form to a row, Form I to Form X.

private let F = Mark.fatha
private let D = Mark.damma
private let K = Mark.kasra
private let S = Mark.sukun
private let SH = Mark.shadda

extension NaqisGrammar {
    /// A noun template: one for every nāqiṣ root, or one per verb type where the root's own weak
    /// letter shows.
    ///
    ///     template      رَامِي  دَاعِي      the same shape for و and ي
    ///     perVerbType   مَدْعُوّ  مَرْمِيّ    the lām doubled against the pattern's wāw
    ///
    /// Used by: NounStems, NaqisConjugator.derivedNoun.
    enum NounStem: Sendable {
        case template(String)
        case perVerbType([VerbType: String])
    }

    /// The three noun templates of one form. A noun the form doesn't have is nil.
    ///
    /// Used by: nounStems(for:), NaqisConjugator.derivedNoun.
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

    /// The noun templates of a form. The lām is the last letter, where a noun's own ending lands,
    /// so no template writes radical 3. The ḥaraka before it decides what stands there:
    ///   - kasra: ـِي, every ism fāʿil and the masdar of V and VI (رَامِي، مُقْتَضِي، تَقَضِّي)
    ///   - fatḥa: ـَى, every mazīd ism mafʿūl (مُقْتَضَى)
    ///   - a long ā: ء, every masdar on ـَال (إِقْضَاء، اِقْتِضَاء)
    ///
    /// Each ism fāʿil is written in full, رَامِي not رَامٍ, as every other derived noun is shown
    /// without its tanwīn.
    ///
    /// Used by: NaqisConjugator.derivedNoun.
    static func nounStems(for form: VerbForm) -> NounStems {
        switch form {
        case .i:
            // CHOICE: the ism mafʿūl says it is per verb type in the table, so the conjugator need
            // not know which entry is.
            return NounStems(
                ismFail: .template("1\(F)ا2\(K)ي"),                           // رَامِي · دَاعِي · قَاضِي
                ismMaful: .perVerbType([
                    .naqisWaw: "م\(F)1\(S)2\(D)و\(SH)",                       // مَدْعُوّ · مَنْعُوّ
                    .naqisYa: "م\(F)1\(S)2\(K)ي\(SH)",                        // مَرْمِيّ · مَقْضِيّ
                ]),
                // Samāʿī: stored per root, not built.
                masdar: nil)
        case .ii:
            return NounStems(
                ismFail: .template("م\(D)1\(F)2\(SH)\(K)ي"),                  // مُقَضِّي
                ismMaful: .template("م\(D)1\(F)2\(SH)\(F)ى"),                 // مُقَضَّى
                // تَفْعِيل has no room for the lām, and a tāʾ marbūṭa closes the gap: تَسْمِيَة.
                masdar: .template("ت\(F)1\(S)2\(K)ي\(F)ة"))                   // تَقْضِيَة
        case .iii:
            return NounStems(
                ismFail: .template("م\(D)1\(F)ا2\(K)ي"),                      // مُقَاضِي
                ismMaful: .template("م\(D)1\(F)ا2\(F)ى"),                     // مُقَاضَى
                // The fatḥa turns the lām into an alif before the tāʾ: مُنَادَاة.
                masdar: .template("م\(D)1\(F)ا2\(F)اة"))                      // مُقَاضَاة
        case .iv:
            return NounStems(
                ismFail: .template("م\(D)1\(S)2\(K)ي"),                       // مُقْضِي
                ismMaful: .template("م\(D)1\(S)2\(F)ى"),                      // مُقْضَى
                masdar: .template("إ\(K)1\(S)2\(F)اء"))                       // إِقْضَاء · إِعْطَاء
        case .v:
            return NounStems(
                ismFail: .template("م\(D)ت\(F)1\(F)2\(SH)\(K)ي"),             // مُتَقَضِّي
                ismMaful: .template("م\(D)ت\(F)1\(F)2\(SH)\(F)ى"),            // مُتَقَضَّى
                // The ḍamma of تَفَعُّل can't stand before a yāʾ, so it is a kasra: تَمَنِّي.
                masdar: .template("ت\(F)1\(F)2\(SH)\(K)ي"))                   // تَقَضِّي
        case .vi:
            return NounStems(
                ismFail: .template("م\(D)ت\(F)1\(F)ا2\(K)ي"),                 // مُتَقَاضِي
                ismMaful: .template("م\(D)ت\(F)1\(F)ا2\(F)ى"),                // مُتَقَاضَى
                masdar: .template("ت\(F)1\(F)ا2\(K)ي"))                       // تَقَاضِي · تَدَاعِي
        case .vii:
            return NounStems(
                ismFail: .template("م\(D)ن\(S)1\(F)2\(K)ي"),                  // مُنْقَضِي
                // Lāzim: nothing is done to the object, so no ism mafʿūl.
                ismMaful: nil,
                masdar: .template("ا\(K)ن\(S)1\(K)2\(F)اء"))                  // اِنْقِضَاء
        case .viii:
            return NounStems(
                ismFail: .template("م\(D)1\(S)ت\(F)2\(K)ي"),                  // مُقْتَضِي
                ismMaful: .template("م\(D)1\(S)ت\(F)2\(F)ى"),                 // مُقْتَضَى
                masdar: .template("ا\(K)1\(S)ت\(K)2\(F)اء"))                  // اِقْتِضَاء
        case .ix:
            // A colour or defect pattern (اِحْمَرَّ), built on doubling a sound lām. Nil is the
            // answer, not a gap.
            return NounStems(ismFail: nil, ismMaful: nil, masdar: nil)
        case .x:
            return NounStems(
                ismFail: .template("م\(D)س\(S)ت\(F)1\(S)2\(K)ي"),             // مُسْتَقْضِي
                ismMaful: .template("م\(D)س\(S)ت\(F)1\(S)2\(F)ى"),            // مُسْتَقْضَى
                masdar: .template("ا\(K)س\(S)ت\(K)1\(S)2\(F)اء"))             // اِسْتِقْضَاء
        }
    }

    /// The ism ẓarf of Form I. The ʿayn has a fatḥa whatever the present, so the lām is
    /// always ـَى. Written without its tanwīn, as the other nouns are.
    ///
    ///     يَجْرِي → مَجْرَى      يَدْعُو → مَدْعَى
    ///
    /// Used by: NaqisConjugator.regularIsmZarf.
    static let ismZarfStem = "م\(F)1\(S)2\(F)ى"
}
