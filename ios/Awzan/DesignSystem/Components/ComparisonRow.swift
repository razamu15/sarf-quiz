// One row of the comparison table: a pronoun and the word each chart has for it.

import Foundation

/// A pronoun with the two charts' words for it. A side with no word is nil, never an
/// empty word, and `differs` is stated by the caller, not worked out from the words.
///
/// Used by: ComparisonTable, which draws one for each row; the Tables screen's compare
/// view, which builds them; the gallery's CompareComponentsBench; ComparisonRowTests.
public struct ComparisonRow: Identifiable, Equatable, Sendable {
    public let id: String
    /// The pronoun in Arabic (هُوَ).
    public let pronoun: String
    /// The pronoun's English hint ("he"), as the Tables list shows it.
    public let pronounHint: String
    /// Nil when the left chart has no word for this row; `absentWords` is drawn instead.
    public let left: ComparedWord?
    /// Nil when the right chart has no word for this row.
    public let right: ComparedWord?
    /// Whether the two charts' words for this row differ.
    public let differs: Bool

    public init(id: String, pronoun: String, pronounHint: String, left: ComparedWord?, right: ComparedWord?, differs: Bool) {
        self.id = id
        self.pronoun = pronoun
        self.pronounHint = pronounHint
        self.left = left
        self.right = right
        self.differs = differs
    }

    /// Whether the row is drawn as a difference: it differs, or one chart has no word
    /// for it. A word against nothing is a difference to look at, whatever `differs` says.
    ///
    /// Used by: ComparisonTable, for the row's tint and ink; `spokenLabel`.
    var showsAsDiffering: Bool { differs || left == nil || right == nil }

    /// What VoiceOver reads for the row: `he: يَكْتُبُ, and يُكْتَبُ, differ`.
    ///
    /// Used by: ComparisonTable, as each row's one accessibility element; ComparisonRowTests.
    func spokenLabel(absentWords: String, differLabel: String, sameLabel: String) -> String {
        let name = pronounHint.isEmpty ? pronoun : pronounHint
        let words = [left, right].map { $0?.text ?? absentWords }
        return "\(name): \(words[0]), and \(words[1]), \(showsAsDiffering ? differLabel : sameLabel)"
    }
}
