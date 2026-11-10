// The word a card is about, for telling a repeat: the spelling it shows, or the cell it describes.

// CHOICE: one enum of the two ways a card holds its word, not an optional spelling
// beside the word spec: which one a card keys on is a fact of its prompt kind.
/// The word a question puts in front of the student. A card that shows a word
/// is about that spelling, whichever cell it was drawn from; a card that only
/// describes its word is about the cell.
///
///     shown       تَنْصُرُ                            a parse card, which derivative, which form
///     described   نصر · I · present active marfūʿ · 3fs   write the word, match the meaning, pick the derivative
///
/// Used by: RecentQuestion.
enum CardWord: Hashable, Sendable {
    /// The word the card shows, as it is spelt.
    case shown(String)

    /// The word the card asks about without showing it, by its cell or
    /// derived noun.
    case described(WordSpec)
}
