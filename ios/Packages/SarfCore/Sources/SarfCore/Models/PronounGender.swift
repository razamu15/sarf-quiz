// The gender a pronoun slot is said in: masculine, feminine, or common to both.

/// The gender one pronoun slot is said in. The first person has none of its
/// own: a man and a woman both say أَنَا and نَحْنُ.
///
///     masculine   هُوَ · أَنْتُمَا (m)
///     feminine    هِيَ · أَنْتُمَا (f)
///     common      أَنَا · نَحْنُ
///
/// Used by: PronounSlot.gender; in SarfQuiz, the parse card's Gender row (its
/// chips and right answers) and the pool's genders (when the row is live).
public enum PronounGender: CaseIterable, Hashable, Sendable {
    case masculine, feminine, common

    /// The genders a word in this slot is right for.
    ///
    ///     masculine   [masculine]
    ///     common      [masculine, feminine]
    ///
    /// Used by: the parse card's Gender row, its readings and the Full table's
    /// outlined cells, in SarfQuiz and the app.
    public var grammaticalGenders: [GrammaticalGender] {
        switch self {
        case .masculine: return [.masculine]
        case .feminine:  return [.feminine]
        case .common:    return [.masculine, .feminine]
        }
    }
}
