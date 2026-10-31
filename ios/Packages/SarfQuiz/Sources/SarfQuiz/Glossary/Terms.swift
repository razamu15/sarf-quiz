// The names of the grammar ideas the screens label things with.

import SarfCore

extension Tense {
    /// ```
    /// madi   māḍī     مَاضٍ
    /// ```
    ///
    /// Used by: the Tables tense row and chart line.
    public var term: Term {
        switch self {
        case .madi:   return Term("māḍī", "مَاضٍ")
        case .mudari: return Term("muḍāriʿ", "مُضَارِع")
        case .amr:    return Term("amr", "أَمْر")
        }
    }
}

extension Voice {
    /// Used by: the Tables voice row and chart line.
    public var term: Term {
        switch self {
        case .malum:  return Term("maʿrūf", "مَعْرُوف")
        case .majhul: return Term("majhūl", "مَجْهُول")
        }
    }
}

extension Mood {
    /// Used by: the Tables iʿrāb row and chart line.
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
    /// Used by: the Tables search rows.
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
    /// Used by: the Tables rows.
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
