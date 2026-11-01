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
