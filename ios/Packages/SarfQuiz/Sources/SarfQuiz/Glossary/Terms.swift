// The names of the grammar ideas the screens label things with.

import SarfCore

extension Tense {
    /// ```
    /// madi   māḍī     مَاضٍ
    /// ```
    ///
    /// Used by: the Tables tense row and chart line, Practice's chart scope, the
    /// write-the-word card's facts (QuizSpecPrompt.facts), the parse card's tense chips
    /// (QuizModel.answerArea), the Full table peek's chart label (QuizCopy.chartLabel),
    /// Results' miss sentences (past (māḍī)), the answer sheet's facts.
    public var term: Term {
        switch self {
        case .madi:   return Term("māḍī", "مَاضٍ")
        case .mudari: return Term("muḍāriʿ", "مُضَارِع")
        case .amr:    return Term("amr", "أَمْر")
        }
    }

    // CHOICE: the parse card's tense chips say the tense in English (past), while
    // Practice and Tables use its name in Latin letters (māḍī).
    /// The tense said in English, where the term gives its Arabic name in Latin
    /// letters: past for māḍī.
    ///
    /// Used by: the parse card's tense chips, the write-the-word card's facts and the
    /// answer sheet's facts, beside the term's Arabic (past مَاضٍ); Results' miss sentences, before it (past (māḍī)).
    public var translation: String {
        switch self {
        case .madi:   return "past"
        case .mudari: return "present"
        case .amr:    return "command"
        }
    }
}

extension Voice {
    /// Used by: the Tables voice row and chart line, Practice's chart scope, the
    /// write-the-word card's facts (QuizSpecPrompt.facts), the parse card's voice chips
    /// (QuizModel.answerArea), the Full table peek's chart label (QuizCopy.chartLabel),
    /// Results' miss sentences, the answer sheet's facts.
    public var term: Term {
        switch self {
        case .malum:  return Term("maʿrūf", "مَعْرُوف")
        case .majhul: return Term("majhūl", "مَجْهُول")
        }
    }
}

extension Mood {
    /// Used by: the Tables iʿrāb row and chart line, Practice's chart scope, the
    /// write-the-word card's facts (QuizSpecPrompt.facts), the Full table peek's chart label
    /// (QuizCopy.chartLabel), the answer sheet's facts (through IrabState.term).
    public var term: Term {
        switch self {
        case .raf:  return Term("marfūʿ", "مَرْفُوع")
        case .nasb: return Term("manṣūb", "مَنْصُوب")
        case .jazm: return Term("majzūm", "مَجْزُوم")
        }
    }
}

extension VerbTypeGroup {
    /// The name a student knows the type by.
    ///
    ///     ajwaf   Hollow   أَجْوَف
    ///
    /// Used by: the Tables search rows, the app's debug page (each verb type's engine).
    public var term: Term {
        switch self {
        case .salim:  return Term("Sound", "سَالِم")
        case .mahmuz: return Term("Hamzated", "مَهْمُوز")
        case .mudaaf: return Term("Doubled", "مُضَاعَف")
        case .mithal: return Term("Assimilated", "مِثَال")
        case .ajwaf:  return Term("Hollow", "أَجْوَف")
        case .naqis:  return Term("Defective", "نَاقِص")
        case .lafif:  return Term("Lafīf", "لَفِيف")
        }
    }
}

extension PronounSlot {
    /// The pronoun a slot answers to, and how it is said in English.
    ///
    ///     p3ms   he   هُوَ
    ///
    /// The two duals of a person share their Arabic (`هُمَا`), and the English tells
    /// them apart.
    ///
    /// Used by: the Tables rows, the write-the-word card's facts (QuizSpecPrompt.facts),
    /// MeaningService.verbMeaning (the subject of each reading), the Full table
    /// peek's cells (QuizPeekModel), the parse card's doer chips (QuizModel.answerArea),
    /// Results' miss sentences (she, you (m)), the answer sheet's facts.
    public var term: Term {
        switch self {
        case .p3ms: return Term("he", "هُوَ")
        case .p3md: return Term("they two (m)", "هُمَا")
        case .p3mp: return Term("they (m, 3+)", "هُمْ")
        case .p3fs: return Term("she", "هِيَ")
        case .p3fd: return Term("they two (f)", "هُمَا")
        case .p3fp: return Term("they (f, 3+)", "هُنَّ")
        case .p2ms: return Term("you (m)", "أَنْتَ")
        case .p2md: return Term("you two (m)", "أَنْتُمَا")
        case .p2mp: return Term("you (m, 3+)", "أَنْتُمْ")
        case .p2fs: return Term("you (f)", "أَنْتِ")
        case .p2fd: return Term("you two (f)", "أَنْتُمَا")
        case .p2fp: return Term("you (f, 3+)", "أَنْتُنَّ")
        case .p1s: return Term("I", "أَنَا")
        case .p1p: return Term("we", "نَحْنُ")
        }
    }
}

// CHOICE: the chips of the Gender, Person and Number rows say the value in English
// beside its Arabic name, as the doer chips say the pronoun.
extension GrammaticalGender {
    /// ```
    /// masculine   مُذَكَّر
    /// ```
    ///
    /// Used by: the parse card's Gender chips (QuizModel.answerArea), Results' miss
    /// sentences.
    public var term: Term {
        switch self {
        case .masculine: return Term("masculine", "مُذَكَّر")
        case .feminine:  return Term("feminine", "مُؤَنَّث")
        }
    }
}

extension GrammaticalPerson {
    /// ```
    /// first   1st   مُتَكَلِّم
    /// ```
    ///
    /// Used by: the parse card's Person chips (QuizModel.answerArea), Results' miss
    /// sentences.
    public var term: Term {
        switch self {
        case .first:  return Term("1st", "مُتَكَلِّم")
        case .second: return Term("2nd", "مُخَاطَب")
        case .third:  return Term("3rd", "غَائِب")
        }
    }
}

// CHOICE: مُثَنًّى with its tanwīn, as the Full table's column head writes it.
extension GrammaticalNumber {
    /// ```
    /// dual   مُثَنًّى
    /// ```
    ///
    /// Used by: the parse card's Number chips (QuizModel.answerArea), Results' miss
    /// sentences.
    public var term: Term {
        switch self {
        case .singular: return Term("singular", "مُفْرَد")
        case .dual:     return Term("dual", "مُثَنًّى")
        case .plural:   return Term("plural", "جَمْع")
        }
    }
}

extension VerbForm {
    // CHOICE: II–X are typed out with their wazn, not read from the engine's
    // waznName; a test keeps the two the same.
    /// A form as a chip names it: its numeral, and the pattern it is known by
    /// on sight. Form I has no one pattern (its bāb decides), so it reads
    /// mujarrad, the bare verb.
    ///
    ///     ii   II   فَعَّلَ
    ///     i    I    مُجَرَّد
    ///
    /// Tables writes Form I with the shown verb's own pattern (فَعَلَ) instead.
    ///
    /// Used by: Practice's form chips, the parse card's form row, the write-the-word
    /// card's Form row (its English alone, QuizSpecPrompt.facts).
    public var term: Term {
        switch self {
        case .i:    return Term("I", "مُجَرَّد")
        case .ii:   return Term("II", "فَعَّلَ")
        case .iii:  return Term("III", "فَاعَلَ")
        case .iv:   return Term("IV", "أَفْعَلَ")
        case .v:    return Term("V", "تَفَعَّلَ")
        case .vi:   return Term("VI", "تَفَاعَلَ")
        case .vii:  return Term("VII", "اِنْفَعَلَ")
        case .viii: return Term("VIII", "اِفْتَعَلَ")
        case .ix:   return Term("IX", "اِفْعَلَّ")
        case .x:    return Term("X", "اِسْتَفْعَلَ")
        }
    }

    // CHOICE: each name is typed out, not built from the saved id as "Form \(rawValue)".
    /// A form named by its numeral, in English only.
    ///
    ///     ii   Form II
    ///
    /// Used by: the pick-the-derivative pills, the which-form
    /// options (beside fullName's Arabic), the answer sheet's facts, the
    /// answer sheet's chart label, the Tables chart line, Results' miss sentences.
    public var name: String {
        switch self {
        case .i:    return "Form I"
        case .ii:   return "Form II"
        case .iii:  return "Form III"
        case .iv:   return "Form IV"
        case .v:    return "Form V"
        case .vi:   return "Form VI"
        case .vii:  return "Form VII"
        case .viii: return "Form VIII"
        case .ix:   return "Form IX"
        case .x:    return "Form X"
        }
    }

    /// A form's full name, where there is room for it: the bāb named by its
    /// maṣdar.
    ///
    ///     ii   Form II (tafʿīl)   بَابُ التَّفْعِيل
    ///
    /// Used by: the drills' titles, the which-form options and the derived-form
    /// question's sheet fact (its Arabic).
    public var fullName: Term {
        switch self {
        // CHOICE: Form I's Arabic is kept unvowelled; the other nine are vowelled.
        case .i:    return Term("Form I (mujarrad)", "الثلاثي المجرد")
        case .ii:   return Term("Form II (tafʿīl)", "بَابُ التَّفْعِيل")
        case .iii:  return Term("Form III (mufāʿala)", "بَابُ المُفَاعَلَة")
        case .iv:   return Term("Form IV (ifʿāl)", "بَابُ الإِفْعَال")
        case .v:    return Term("Form V (tafaʿʿul)", "بَابُ التَّفَعُّل")
        case .vi:   return Term("Form VI (tafāʿul)", "بَابُ التَّفَاعُل")
        case .vii:  return Term("Form VII (infiʿāl)", "بَابُ الانْفِعَال")
        case .viii: return Term("Form VIII (iftiʿāl)", "بَابُ الافْتِعَال")
        case .ix:   return Term("Form IX (ifʿilāl)", "بَابُ الافْعِلَال")
        case .x:    return Term("Form X (istifʿāl)", "بَابُ الاسْتِفْعَال")
        }
    }
}

extension DerivedNounType {
    /// ```
    /// ismFail   ism fāʿil   اسْم فَاعِل
    /// ```
    ///
    /// Used by: the which-derivative options, the pick-the-derivative pill and
    /// ask, the derived questions' sheet facts, Results' miss sentences.
    public var term: Term {
        switch self {
        case .ismFail:  return Term("ism fāʿil", "اسْم فَاعِل")
        case .ismMaful: return Term("ism mafʿūl", "اسْم مَفْعُول")
        case .masdar:   return Term("maṣdar", "مَصْدَر")
        case .ismZarf:  return Term("ism ẓarf", "اسْم ظَرْف")
        case .ismAla:   return Term("ism āla", "اسْم آلَة")
        }
    }

    // CHOICE: the English alone. The ask builds "doer noun (ism fāʿil)" from it
    // and the term.
    /// The noun said in English: doer noun for ism fāʿil.
    ///
    /// Used by: the pick-the-derivative ask and pill, the answer sheet's facts,
    /// Results' miss sentences (doer noun (ism fāʿil)).
    public var translation: String {
        switch self {
        case .ismFail:  return "doer noun"
        case .ismMaful: return "receiver noun"
        case .masdar:   return "verbal noun"
        case .ismZarf:  return "place/time noun"
        case .ismAla:   return "tool noun"
        }
    }
}

extension Bab {
    /// A bāb named by its two vowels, and by the verb a handout gives for it.
    ///
    ///     au   fatḥa / ḍamma   نَصَرَ يَنْصُرُ
    ///
    /// Used by: the parse card's bāb fact, which the answer sheet shows under a Form I verb.
    public var term: Term {
        switch self {
        case .au: return Term("fatḥa / ḍamma", "نَصَرَ يَنْصُرُ")
        case .ai: return Term("fatḥa / kasra", "ضَرَبَ يَضْرِبُ")
        case .aa: return Term("fatḥa / fatḥa", "فَتَحَ يَفْتَحُ")
        case .ia: return Term("kasra / fatḥa", "سَمِعَ يَسْمَعُ")
        case .uu: return Term("ḍamma / ḍamma", "كَرُمَ يَكْرُمُ")
        case .ii: return Term("kasra / kasra", "حَسِبَ يَحْسِبُ")
        }
    }
}
