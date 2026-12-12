// One right answer in an Explain card's list: its name, whether it was picked, and the word where it belongs.

/// One right answer of a row whose right answers were not all picked.
///
///     marfūʿ   ＋ you missed this            يُدَلَّى
///     manṣūb   ✓ you picked this          لَنْ يُدَلَّى
///     majhūl   ＋ you missed this             خِفْتَ   you (m) were feared
///
/// Used by: WhyCardContents, which holds them and shortens them for the strip;
/// WhyRightAnswers, which draws one.
public struct WhyCardRightAnswer: Equatable, Sendable {
    /// The chip's name: `marfūʿ`, `you (m)`.
    public let name: String
    public let isPicked: Bool
    /// `you picked this` or `you missed this`.
    public let status: String
    /// The pronoun the word is read with: `أَنْتِ`. Nil when the list needs none.
    public let pronoun: String?
    /// `لَنْ` or `لَمْ` before the word; nil when nothing governs it.
    public let particle: String?
    public let word: String
    /// The word's English, where nothing before it tells two answers apart; nil draws none.
    public let meaning: String?

    public init(name: String, isPicked: Bool, status: String, pronoun: String?, particle: String?, word: String,
                meaning: String?) {
        self.name = name
        self.isPicked = isPicked
        self.status = status
        self.pronoun = pronoun
        self.particle = particle
        self.word = word
        self.meaning = meaning
    }

    /// What is read before the word, in `sign`: `أَنْتِ`, `لَنْ`, `أَنْتِ لَنْ`. Nil when the word
    /// stands alone.
    ///
    /// Used by: WhyRightAnswers.withItsLead(_:).
    var lead: String? {
        let before = [pronoun, particle].compactMap { $0 }
        return before.isEmpty ? nil : before.joined(separator: " ")
    }
}
