// Each pronoun slot's person, number and gender, written out slot by slot in chart order.

// CHOICE: written out for each slot, never read off the raw value "3ms", so the
// first person's common gender is stated where it applies.
extension PronounSlot {
    /// The person this slot is said in.
    ///
    ///     p3fs   third     هِيَ
    ///     p1s    first     أَنَا
    ///
    /// Used by: the parse card's Person row, its readings and the Full table's
    /// outlined cells; the pool's persons, in SarfQuiz.
    public var person: GrammaticalPerson {
        switch self {
        case .p3ms: return .third
        case .p3md: return .third
        case .p3mp: return .third
        case .p3fs: return .third
        case .p3fd: return .third
        case .p3fp: return .third
        case .p2ms: return .second
        case .p2md: return .second
        case .p2mp: return .second
        case .p2fs: return .second
        case .p2fd: return .second
        case .p2fp: return .second
        case .p1s:  return .first
        case .p1p:  return .first
        }
    }

    // CHOICE: نَحْنُ is plural, though the Full table spans it over the dual column too.
    /// The number this slot is said in.
    ///
    ///     p3md   dual           هُمَا
    ///     p1p    plural   نَحْنُ
    ///
    /// Used by: the parse card's Number row, its readings and the Full table's
    /// outlined cells; the pool's numbers, in SarfQuiz.
    public var number: PronounNumber {
        switch self {
        case .p3ms: return .singular
        case .p3md: return .dual
        case .p3mp: return .plural
        case .p3fs: return .singular
        case .p3fd: return .dual
        case .p3fp: return .plural
        case .p2ms: return .singular
        case .p2md: return .dual
        case .p2mp: return .plural
        case .p2fs: return .singular
        case .p2fd: return .dual
        case .p2fp: return .plural
        case .p1s:  return .singular
        case .p1p:  return .plural
        }
    }

    /// The gender this slot is said in. The first person's is common.
    ///
    ///     p2fd   feminine   أَنْتُمَا
    ///     p1s    common     أَنَا
    ///
    /// Used by: the parse card's Gender row, its readings and the Full table's
    /// outlined cells; the pool's genders, in SarfQuiz.
    public var gender: PronounGender {
        switch self {
        case .p3ms: return .masculine
        case .p3md: return .masculine
        case .p3mp: return .masculine
        case .p3fs: return .feminine
        case .p3fd: return .feminine
        case .p3fp: return .feminine
        case .p2ms: return .masculine
        case .p2md: return .masculine
        case .p2mp: return .masculine
        case .p2fs: return .feminine
        case .p2fd: return .feminine
        case .p2fp: return .feminine
        case .p1s:  return .common
        case .p1p:  return .common
        }
    }
}
