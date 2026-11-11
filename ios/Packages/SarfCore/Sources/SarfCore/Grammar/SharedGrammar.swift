// Grammar facts that hold for every verb type.

/// What is true of a form whatever the verb type.
struct FormFacts {
    /// False only for Form IX, which is shown for recognition and has no
    /// conjugation yet.
    let isConjugable: Bool

    /// Whether the form has a passive. Form VII doesn't: it never takes an object.
    let hasMajhul: Bool
}

extension VerbForm {
    /// Used by: ConjugationService (`conjugates`, `hasPassive`).
    var facts: FormFacts {
        switch self {
        case .i:    return FormFacts(isConjugable: true,  hasMajhul: true)
        case .ii:   return FormFacts(isConjugable: true,  hasMajhul: true)
        case .iii:  return FormFacts(isConjugable: true,  hasMajhul: true)
        case .iv:   return FormFacts(isConjugable: true,  hasMajhul: true)
        case .v:    return FormFacts(isConjugable: true,  hasMajhul: true)
        case .vi:   return FormFacts(isConjugable: true,  hasMajhul: true)
        case .vii:  return FormFacts(isConjugable: true,  hasMajhul: false)
        case .viii: return FormFacts(isConjugable: true,  hasMajhul: true)
        case .ix:   return FormFacts(isConjugable: false, hasMajhul: false)
        case .x:    return FormFacts(isConjugable: true,  hasMajhul: true)
        }
    }
}

/// First letters that swallow Form VIII's infixed taa:
///
///     دعو  →  اِدَّعَى      not  اِدْتَعَى
///     ضرب  →  اِضْطَرَبَ    not  اِضْتَرَبَ
///
/// No engine does this substitution yet, so ConjugationService answers nil for
/// these roots in Form VIII rather than build a word nobody says.
///
/// Used by: ConjugationService (`chartExists`, `derivedNoun`).
let iftiaalAssimilatingFaa: Set<Unicode.Scalar> = ["د", "ذ", "ز", "ص", "ض", "ط", "ظ"]

extension PronounSlot {
    /// The letter the muḍāriʿ starts with. It depends on the pronoun and nothing
    /// else.
    ///
    ///     p3ms   يَـ     p3fs   تَـ     p1s   أَـ     p1p   نَـ
    ///
    /// Used by: the engines, when they build a muḍāriʿ word.
    var mudariPrefixLetter: Unicode.Scalar {
        switch self {
        case .p3ms: return "ي"
        case .p3md: return "ي"
        case .p3mp: return "ي"
        case .p3fs: return "ت"
        case .p3fd: return "ت"
        case .p3fp: return "ي"
        case .p2ms: return "ت"
        case .p2md: return "ت"
        case .p2mp: return "ت"
        case .p2fs: return "ت"
        case .p2fd: return "ت"
        case .p2fp: return "ت"
        case .p1s:  return "أ"
        case .p1p:  return "ن"
        }
    }
}

extension VerbForm {
    /// The ḥaraka on that letter. It depends on the form and the voice, never the
    /// verb type. Two rules, written out form by form so each row can be checked
    /// alone:
    ///   - the majhūl always takes ḍamma
    ///   - the maʿlūm takes ḍamma in Forms II, III and IV, fatḥa in the rest
    ///
    /// Form IX is not conjugated and is listed for completeness.
    ///
    /// Used by: the engines, when they build a muḍāriʿ word.
    var mudariPrefixHaraka: MudariPrefixHaraka {
        switch self {
        case .i:    return MudariPrefixHaraka(malum: .fatha, majhul: .damma)
        case .ii:   return MudariPrefixHaraka(malum: .damma, majhul: .damma)
        case .iii:  return MudariPrefixHaraka(malum: .damma, majhul: .damma)
        case .iv:   return MudariPrefixHaraka(malum: .damma, majhul: .damma)
        case .v:    return MudariPrefixHaraka(malum: .fatha, majhul: .damma)
        case .vi:   return MudariPrefixHaraka(malum: .fatha, majhul: .damma)
        case .vii:  return MudariPrefixHaraka(malum: .fatha, majhul: .damma)
        case .viii: return MudariPrefixHaraka(malum: .fatha, majhul: .damma)
        case .ix:   return MudariPrefixHaraka(malum: .fatha, majhul: .damma)
        case .x:    return MudariPrefixHaraka(malum: .fatha, majhul: .damma)
        }
    }
}

/// Which of the four stem tables a chart is built on. The mood changes only the
/// endings, so it has no part in it.
///
/// Used by: every engine's stem table, ChartShape.stemChart.
enum StemChart: Hashable, Sendable {
    case madiMalum, madiMajhul, mudariMalum, mudariMajhul
}

/// Which row of endings a chart takes. The command takes the majzūm's.
///
/// Used by: every engine's ending tables, ChartShape.endingSet.
enum EndingSet: Hashable, Sendable {
    case madi, mudariRaf, mudariNasb, mudariJazm
}

extension ChartShape {
    /// The stem table the chart reads. The command reads the muḍāriʿ maʿlūm
    /// stems: it is the majzūm muḍāriʿ without its prefix.
    ///
    ///     يَكْتُبْ  →  اُكْتُبْ     the same stem, one without the prefix and one with a hamza
    ///
    /// Used by: every engine, to find the stem.
    var stemChart: StemChart {
        switch (tense, voice) {
        case (.madi, .malum):   return .madiMalum
        case (.madi, .majhul):  return .madiMajhul
        case (.mudari, .malum): return .mudariMalum
        case (.mudari, .majhul): return .mudariMajhul
        // A passive command is not one of the nine, so `voice` is always maʿlūm here.
        case (.amr, _):         return .mudariMalum
        }
    }

    /// The endings the chart takes. Every verb type has its own table for each
    /// set; which set a chart wants is the same for all of them.
    ///
    /// Used by: every engine, to find the endings.
    var endingSet: EndingSet {
        switch (tense, mood) {
        case (.madi, _):        return .madi
        case (.mudari, .raf):   return .mudariRaf
        case (.mudari, .nasb):  return .mudariNasb
        case (.mudari, .jazm):  return .mudariJazm
        case (.mudari, nil):    preconditionFailure("a muḍāriʿ chart always has a mood")
        case (.amr, _):         return .mudariJazm
        }
    }
}

/// Whether the past verb's attached subject pronoun is vowelled. Where it is,
/// the last radical takes a sukūn, so a doubled verb unfolds and a hollow one
/// shortens:
///
///     sakin        مَدَّ  مَدَّا  مَدُّوا      قَالَ  قَالُوا
///     mutaharrik   مَدَدْتُ  مَدَدْنَا        قُلْتُ  قُلْنَا
///
/// A slot with no attached pronoun (3ms, 3fs) counts as sākin.
///
/// Used by: PronounSlot.madiEndingClass, and the muḍāʿaf and ajwaf stem tables,
/// which hold one past stem for each; the past voice tips, in SarfQuiz.
public enum MadiEndingClass: Hashable, Sendable {
    case sakin, mutaharrik
}

/// Whether the present verb takes iʿrāb. Nūn al-niswa fixes the ending whatever
/// the mood, so those two slots are mabnī; every other slot is muʿrab:
///
///     murab   يَمُدُّ      لَنْ يَمُدَّ        the ending changes with the mood
///     mabni   يَمْدُدْنَ   لَنْ يَمْدُدْنَ     it never does
///
/// The command has no class of its own: it is the majzūm muḍāriʿ without its
/// prefix, so it reads this one (اُمْدُدْنَ).
///
/// Used by: PronounSlot.mudariEndingClass, the muḍāʿaf stem tables, which hold
/// one present stem for each, and the parse card's iʿrāb row, in SarfQuiz.
public enum MudariEndingClass: Hashable, Sendable {
    case murab, mabni
}

extension PronounSlot {
    /// The past ending class of this slot. It depends on the pronoun and nothing
    /// else.
    ///
    /// Used by: the muḍāʿaf and ajwaf engines, to pick a past stem; the past
    /// voice tips, in SarfQuiz, to tell a merged doubled cell (مُدَّ).
    public var madiEndingClass: MadiEndingClass {
        switch self {
        case .p3ms: return .sakin
        case .p3md: return .sakin
        case .p3mp: return .sakin
        case .p3fs: return .sakin
        case .p3fd: return .sakin
        case .p3fp: return .mutaharrik
        case .p2ms: return .mutaharrik
        case .p2md: return .mutaharrik
        case .p2mp: return .mutaharrik
        case .p2fs: return .mutaharrik
        case .p2fd: return .mutaharrik
        case .p2fp: return .mutaharrik
        case .p1s:  return .mutaharrik
        case .p1p:  return .mutaharrik
        }
    }

    /// The present ending class of this slot, for the muḍāriʿ and the command.
    /// It depends on the pronoun and nothing else.
    ///
    /// Used by: the muḍāʿaf engine, to pick a present or command stem; the parse
    /// card's iʿrāb row, its sheet's parse line and its readings, in SarfQuiz, to
    /// tell a mabnī muḍāriʿ.
    public var mudariEndingClass: MudariEndingClass {
        switch self {
        case .p3ms: return .murab
        case .p3md: return .murab
        case .p3mp: return .murab
        case .p3fs: return .murab
        case .p3fd: return .murab
        case .p3fp: return .mabni
        case .p2ms: return .murab
        case .p2md: return .murab
        case .p2mp: return .murab
        case .p2fs: return .murab
        case .p2fd: return .murab
        case .p2fp: return .mabni
        case .p1s:  return .murab
        case .p1p:  return .murab
        }
    }

    /// Whether the muḍāriʿ shows its mood as the last radical's ḥaraka, so the
    /// three moods look different. True for the five slots with no suffix:
    ///
    ///     يَكْتُبُ  يَكْتُبَ  يَكْتُبْ
    ///
    /// The rest show it by keeping or dropping a nūn, so naṣb and jazm look
    /// alike (يَكْتُبَانِ يَكْتُبَا يَكْتُبَا), or never change (يَكْتُبْنَ).
    ///
    /// Used by: the nāqiṣ engine, whose weak last radical takes the naṣb fatḥa
    /// (يَرْمِيَ) and drops in the jazm and the command (يَرْمِ، اِرْمِ).
    var marksMoodOnLastRadical: Bool {
        switch self {
        case .p3ms: return true
        case .p3md: return false
        case .p3mp: return false
        case .p3fs: return true
        case .p3fd: return false
        case .p3fp: return false
        case .p2ms: return true
        case .p2md: return false
        case .p2mp: return false
        case .p2fs: return false
        case .p2fd: return false
        case .p2fp: return false
        case .p1s:  return true
        case .p1p:  return true
        }
    }
}
