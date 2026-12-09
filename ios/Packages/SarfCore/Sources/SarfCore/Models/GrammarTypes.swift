// The shapes the grammar tables are written in.

/// What a letter carries: one of the three vowels, a sukūn, or nothing written.
///
///     كَتَبَ   .vowel(.fatha)     كَتَبْتُ   .sukun     يَرْمُوا   .unmarked
///
/// A sukūn is not a `Haraka`: a bāb's vowel or a prefix's vowel can never be
/// one, so `Haraka` stays the three vowels and this wraps them.
///
/// Used by: Affix.
enum Vocalization: Hashable, Sendable {
    case vowel(Haraka)
    case sukun
    /// Nothing is written on it. Not a missing fact: the tables say so on purpose.
    case unmarked

    /// The mark as a scalar, or nil for `.unmarked`.
    var scalar: Unicode.Scalar? {
        switch self {
        case .vowel(let haraka): return haraka.scalar
        case .sukun:             return Mark.sukun
        case .unmarked:          return nil
        }
    }

    /// The mark as it is written into a word: empty for `.unmarked`.
    var string: String {
        scalar.map { String($0) } ?? ""
    }
}

/// An ending: the mark on the last radical, then the letters that follow it.
/// Stem + mark + suffix is the word.
///
///     Affix(.sukun, "تُ")   →   كَتَب + ْ + تُ = كَتَبْتُ
///
/// Used by: every verb type's ending tables, Templates.joinEnding.
struct Affix: Hashable, Sendable {
    let mark: Vocalization
    let suffix: String

    init(_ mark: Vocalization, _ suffix: String) {
        self.mark = mark
        self.suffix = suffix
    }
}

/// The ḥaraka on the muḍāriʿ prefix letter, for each voice.
///
///     Form II   malum: ḍamma (يُفَعِّلُ)   majhul: ḍamma
///     Form V    malum: fatḥa (يَتَفَعَّلُ)   majhul: ḍamma
///
/// Used by: VerbForm.mudariPrefixHaraka.
struct MudariPrefixHaraka: Hashable, Sendable {
    let malum: Haraka
    let majhul: Haraka

    subscript(voice: Voice) -> Haraka {
        switch voice {
        case .malum:  return malum
        case .majhul: return majhul
        }
    }
}

/// A stem is a template with 1, 2 and 3 where the radicals go. It leaves out
/// the last radical's ḥaraka, which the ending supplies.
///
///     .template("1\(F)2\(F)3")        كَتَبَ     one template, whatever the bāb
///     .perBab([.au: …, .ia: …])         Form I, where the bāb gives the ʿayn's vowel
///
/// Used by: VerbFormStems, SalimGrammar, MithalGrammar.
enum VerbStem: Sendable {
    /// One template, whatever the bāb.
    case template(String)
    /// One template for each bāb: Form I maʿlūm, where the ʿayn's vowel
    /// comes from the bāb.
    case perBab([Bab: String])
    /// The form has no such chart: Form VII has no passive, and Form IX is
    /// shown for recognition only.
    case noChart

    /// The template, or nil when there is none. A per-bāb stem asked without
    /// a bāb has none: the bāb is never guessed.
    func resolve(bab: Bab?) -> String? {
        switch self {
        case .template(let template): return template
        case .perBab(let templates):  return bab.flatMap { templates[$0] }
        case .noChart:                return nil
        }
    }
}

/// The four verb stems of one form. The command has none of its own: it reads
/// `mudariMalum`, the way every muḍāriʿ chart does.
///
/// Used by: SalimGrammar.stems(for:), MahmuzGrammar.stems(for:),
/// MithalGrammar.FormStemShape.mazid, AjwafGrammar.FormStemShape.sound.
struct VerbFormStems: Sendable {
    let madiMalum: VerbStem
    let madiMajhul: VerbStem
    let mudariMalum: VerbStem
    let mudariMajhul: VerbStem

    subscript(chart: StemChart) -> VerbStem {
        switch chart {
        case .madiMalum:    return madiMalum
        case .madiMajhul:   return madiMajhul
        case .mudariMalum:  return mudariMalum
        case .mudariMajhul: return mudariMajhul
        }
    }
}

/// The three noun templates of one form, each one template for every root of the
/// verb type. A noun the form doesn't have is nil.
///
///     UniformNounStems(ismFail: "1\(F)ا2\(K)3", ismMaful: …, masdar: nil)    Form I
///
/// Used by: SalimGrammar.nounStems(for:), MahmuzGrammar.nounStems(for:),
/// MithalGrammar.nounStems(for:), MudaafGrammar.nounStems(for:).
struct UniformNounStems: Sendable {
    let ismFail: String?
    let ismMaful: String?
    let masdar: String?

    subscript(type: DerivedNounType) -> String? {
        switch type {
        case .ismFail:  return ismFail
        case .ismMaful: return ismMaful
        case .masdar:   return masdar
        }
    }
}

/// A noun template: one for every root of the verb type, or one per verb type
/// where the root's own weak letter shows.
///
///     template      قَائِل  رَامِي      the same shape for و and ي
///     perVerbType   مَقُول  مَبِيع      ḍamma before a و, kasra before a ي
///
/// Used by: VerbTypeNounStems.
enum VerbTypeNounStem: Sendable {
    case template(String)
    case perVerbType([VerbType: String])
}

/// The three noun templates of one form, where a noun may differ by verb type.
/// A noun the form doesn't have is nil.
///
/// Used by: NaqisGrammar.nounStems(for:), AjwafGrammar.nounStems(for:),
/// NaqisConjugator.derivedNoun, AjwafConjugator.derivedNoun.
struct VerbTypeNounStems: Sendable {
    let ismFail: VerbTypeNounStem?
    let ismMaful: VerbTypeNounStem?
    let masdar: VerbTypeNounStem?

    subscript(type: DerivedNounType) -> VerbTypeNounStem? {
        switch type {
        case .ismFail:  return ismFail
        case .ismMaful: return ismMaful
        case .masdar:   return masdar
        }
    }
}
