// The number a pronoun slot is said in: one, two, or three or more.

/// The number one pronoun slot is said in. نَحْنُ is plural.
///
///     singular   هُوَ · أَنَا
///     dual       هُمَا · أَنْتُمَا
///     plural     هُمْ · أَنْتُنَّ · نَحْنُ
///
/// Used by: PronounSlot.number; in SarfQuiz, the parse card's Number row (its
/// chips and right answers) and the pool's numbers (when the row is live).
public enum PronounNumber: CaseIterable, Hashable, Sendable {
    case singular, dual, plural

    /// The numbers a word in this slot is right for.
    ///
    ///     singular   [singular]
    ///     plural     [plural]
    ///
    /// Used by: the parse card's Number row, its readings and the Full table's
    /// outlined cells, in SarfQuiz and the app.
    public var grammaticalNumbers: [GrammaticalNumber] {
        switch self {
        case .singular: return [.singular]
        case .dual:     return [.dual]
        case .plural:   return [.plural]
        }
    }
}
