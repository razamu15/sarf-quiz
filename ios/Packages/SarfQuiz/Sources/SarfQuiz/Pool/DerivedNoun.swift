// One derived noun a verb makes: which noun it is, and the word.

import SarfCore

/// One of the derived nouns a verb has in one form.
///
///     كتب, Form I   ismFail كَاتِب · ismMaful مَكْتُوب · masdar كِتَابَة
///
/// Used by: the pool's walk for the derived-noun quiz (it counts them), the
/// three derived-noun builders (they ask about one).
public struct DerivedNoun: Hashable, Sendable {
    public let derivedNounType: DerivedNounType
    /// The noun exactly as the engine wrote it.
    public let word: String
}
