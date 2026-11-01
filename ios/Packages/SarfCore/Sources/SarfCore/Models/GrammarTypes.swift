// The shapes the grammar tables are written in.

/// What the last radical carries before an ending.
///
///     كَتَبَ   fatha     كَتَبْتُ   sukun     يَرْمُوا   bare
///
/// Used by: Affix.
enum FinalMark: Hashable, Sendable {
    case fatha, damma, kasra, sukun
    /// Nothing is written on it.
    case bare

    /// The mark as a scalar, or nil for `.bare`.
    var scalar: Unicode.Scalar? {
        switch self {
        case .fatha: return Mark.fatha
        case .damma: return Mark.damma
        case .kasra: return Mark.kasra
        case .sukun: return Mark.sukun
        case .bare:  return nil
        }
    }

    /// The mark as it is written into a word: empty for `.bare`.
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
    let mark: FinalMark
    let suffix: String

    init(_ mark: FinalMark, _ suffix: String) {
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
