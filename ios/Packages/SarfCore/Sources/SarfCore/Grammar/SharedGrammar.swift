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
