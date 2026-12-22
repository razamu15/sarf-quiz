// The names of what a student covers: the seven tables, the families of verbs, and the three levels.

extension CoveredTable {
    /// A table's plain English name, and its Arabic.
    ///
    ///     past   The past   مَاضٍ
    ///
    /// Used by: the coverage lists, Home's card, Practice's cards, the sheet of what is not
    /// covered yet; CoverageTermsTests.
    public var term: Term {
        switch self {
        case .past:            return Term("The past", "مَاضٍ")
        case .present:         return Term("The present", "مُضَارِع")
        case .mansubAndMajzum: return Term("Manṣūb and majzūm", "مَنْصُوب وَمَجْزُوم")
        case .command:         return Term("The command", "أَمْر")
        case .passivePast:     return Term("The past passive", "مَاضٍ مَجْهُول")
        case .passivePresent:  return Term("The present passive", "مُضَارِع مَجْهُول")
        case .derivedNouns:    return Term("Derived nouns", "المُشْتَقَّات")
        }
    }

    /// A table's Arabic name in Latin letters, said beside the term. Nil for manṣūb and
    /// majzūm, whose term already is.
    ///
    ///     past   māḍī
    ///
    /// Used by: the coverage lists and the sheet of what is not covered yet, between the
    /// name and the Arabic; CoverageTermsTests.
    public var latinName: String? {
        switch self {
        case .past:            return "māḍī"
        case .present:         return "muḍāriʿ"
        case .mansubAndMajzum: return nil
        case .command:         return "amr"
        case .passivePast:     return "māḍī majhūl"
        case .passivePresent:  return "muḍāriʿ majhūl"
        case .derivedNouns:    return "mushtaqqāt"
        }
    }
}

extension VerbTypeFamily {
    /// A family's name, in English and in Arabic.
    ///
    ///     weak   Weak   مُعْتَلّ
    ///
    /// Used by: the coverage lists, Home's line naming the verbs; CoverageTermsTests.
    public var term: Term {
        switch self {
        case .sound:    return Term("Sound", "سَالِم")
        case .doubled:  return Term("Doubled", "مُضَاعَف")
        case .weak:     return Term("Weak", "مُعْتَلّ")
        case .hamzated: return Term("Hamzated", "مَهْمُوز")
        }
    }
}

extension StudentLevel {
    /// A level's name, in English and in Arabic.
    ///
    ///     beginner   Beginner   مُبْتَدِئ
    ///
    /// Used by: the level question's cards; CoverageTermsTests.
    public var term: Term {
        switch self {
        case .beginner:     return Term("Beginner", "مُبْتَدِئ")
        case .intermediate: return Term("Intermediate", "مُتَوَسِّط")
        case .advanced:     return Term("Advanced", "مُتَقَدِّم")
        }
    }
}
