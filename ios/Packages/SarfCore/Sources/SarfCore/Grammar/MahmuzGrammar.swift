// The mahmūz tables: sālim's stems, endings and nouns, and two tables of its own.
//
// Written one row to a line, in the order of mahmuz-grammar.js, so each row
// reads against it. Each stem row names the mahmūz verbs that use it.

/// The mahmūz tables. A mahmūz root is a sound root whose hamza is written on a
/// different carrier depending on its neighbours, so every stem, ending and noun
/// is sālim's. The seat is chosen after the word is built, by `HamzaSeating`.
///
///     stems(for: .i)    →   sālim's Form I     (أَخَذَ يَأْخُذُ, سَأَلَ يَسْأَلُ, قَرَأَ يَقْرَأُ)
///     amrDropsFaa       →   ءخذ ءكل ءمر        (خُذْ كُلْ مُرْ)
///
/// FUTURE FIX, shared stem types: these rows are `SalimGrammar.FormStems` and
/// `SalimGrammar.NounStems`, so a second engine now has sālim's stem shape. The
/// types belong in `GrammarTypes.swift`, beside `Affix`.
///
/// Used by: MahmuzConjugator.
enum MahmuzGrammar {
    // MARK: Stems

    /// The stems of a form: sālim's, row for row.
    ///
    /// CHOICE: Form IX's stems stay sālim's, and this row reads them like every
    /// other row. Nothing reads them here: Form IX has no charts, and only the
    /// sālim engine builds Form IX's name from its stems.
    ///
    /// Used by: MahmuzConjugator.conjugate.
    static func stems(for form: VerbForm) -> SalimGrammar.FormStems {
        switch form {
        case .i:    return SalimGrammar.stems(for: .i)     // أَخَذَ يَأْخُذُ · سَأَلَ يَسْأَلُ · قَرَأَ يَقْرَأُ
        case .ii:   return SalimGrammar.stems(for: .ii)    // أَكَّلَ يُؤَكِّلُ · بَرَّأَ يُبَرِّئُ
        case .iii:  return SalimGrammar.stems(for: .iii)   // آخَذَ يُؤَاخِذُ (the ءَ + ا of the form contracts)
        case .iv:   return SalimGrammar.stems(for: .iv)    // آذَنَ يُؤْذِنُ · أَقْرَأَ يُقْرِئُ
        case .v:    return SalimGrammar.stems(for: .v)     // تَأَسَّفَ يَتَأَسَّفُ
        case .vi:   return SalimGrammar.stems(for: .vi)    // تَآمَرَ يَتَآمَرُ · تَسَاءَلَ يَتَسَاءَلُ
        case .vii:  return SalimGrammar.stems(for: .vii)   // the form exists; no mahmūz root uses it
        case .viii: return SalimGrammar.stems(for: .viii)  // اِبْتَدَأَ يَبْتَدِئُ · اِمْتَلَأَ يَمْتَلِئُ
        case .ix:   return SalimGrammar.stems(for: .ix)    // recognition only, for every verb type
        case .x:    return SalimGrammar.stems(for: .x)     // اِسْتَأْذَنَ يَسْتَأْذِنُ · اِسْتَأْمَرَ يَسْتَأْمِرُ
        }
    }

    // MARK: Endings

    /// Sālim's endings. An ending goes on the lām, and a mahmūz lām is an ordinary
    /// consonant: قَرَأْتُ is كَتَبْتُ with its hamza seated.
    ///
    /// CHOICE: a function that answers with sālim's, here and for the nouns, so
    /// the conjugator reads every table it uses from this file.
    ///
    /// Used by: MahmuzConjugator.conjugate.
    static func ending(_ set: EndingSet, _ slot: PronounSlot) -> Affix {
        SalimGrammar.ending(set, slot)
    }

    // MARK: Derived nouns

    /// Sālim's noun templates. قَارِئ, مَقْرُوء and مُؤَكِّل are the sālim
    /// patterns with their hamzas seated.
    ///
    /// Used by: MahmuzConjugator.derivedNoun.
    static func nounStems(for form: VerbForm) -> SalimGrammar.NounStems {
        SalimGrammar.nounStems(for: form)
    }

    // MARK: The mahmūz tables

    /// The three verbs whose command drops the fāʾ hamza: خُذْ، كُلْ، مُرْ, not
    /// اُؤْخُذْ. The command is then the regular stem with its sākin fāʾ struck
    /// out, so the ʿayn keeps the vowel the bāb gives it.
    ///
    /// A list, not a rule: أَذِنَ has the same pattern and keeps its hamza
    /// (اِئْذَنْ). These three are the list every handout gives.
    ///
    /// أَمَرَ keeps its hamza after a word in front of it (وَأْمُرْ). The app
    /// builds words, not phrases, so it gives مُرْ.
    ///
    /// Keyed by the root's letters joined, its `key`.
    ///
    /// Used by: MahmuzConjugator.conjugate, for the Form I command.
    static let amrDropsFaa: Set<String> = [
        "ءخذ",   // خُذْ
        "ءكل",   // كُلْ
        "ءمر",   // مُرْ
    ]

    /// The forms of a mahmūz root this engine does not write: no word in any
    /// chart, and no derived noun.
    ///
    /// اِتَّخَذَ, Form VIII of أخذ, turns the fāʾ hamza into a tāʾ that merges with
    /// the form's own. The sālim stem gives اِئْتَخَذَ, which is not a word.
    ///
    /// Keyed by the root's letters joined, its `key`.
    ///
    /// Used by: MahmuzConjugator.conjugate and derivedNoun.
    static let unwrittenForms: [String: Set<VerbForm>] = [
        "ءخذ": [.viii],   // اِتَّخَذَ يَتَّخِذُ: hamza → tāʾ, then idghām
    ]
}
