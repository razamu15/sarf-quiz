// What the answer sheet says about the word once the answer is in.

/// What the answer sheet shows after grading. It is fixed when the question is
/// made. Tips are not here: they depend on what was answered.
///
///     readings   "she helps / will help" · "you (m) help / will help"
///     word       تَنْصُرُ
///     citation   نَصَرَ يَنْصُرُ
///     facts      Form I · مُضَارِع present · مَعْرُوف maʿrūf · مَرْفُوع marfūʿ · هِيَ she · نَصَرَ يَنْصُرُ fatḥa / ḍamma
///     notes      "As in لَمْ يَكْتُبْ." (a from-meaning question's particle; a parse card has none)
///
/// Only SarfQuiz makes one.
///
/// Used by: Question, the answer sheet, History's question screen, Results' miss cards and vocabulary.
public struct Feedback: Hashable, Sendable, Codable {
    // CHOICE: every reading the spelling admits, as a list, not only the drawn
    // cell's: a card that grades هِيَ and أَنْتَ both right reads as both.
    /// The word's English, once for each reading its spelling admits: one for
    /// most words, two for تَنْصُرُ (she, and you). Empty when the word has no
    /// English reading, as some derived nouns don't.
    public let readings: [String]

    /// The word the card is about, as the engine spells it: تَنْصُرُ.
    public let word: String

    /// The word's verb, named by its past and present: نَصَرَ يَنْصُرُ. Every
    /// question's word belongs to a verb that has one.
    public let citation: String

    /// What is known about the word, in the order the sheet reads them. The
    /// sheet decides where each kind goes.
    public let facts: [FeedbackFact]

    /// What stays a sentence: a lesson about the word that no fact holds, with
    /// its Arabic written in.
    public let notes: [String]

    init(readings: [String], word: String, citation: String, facts: [FeedbackFact], notes: [String]) {
        self.readings = readings
        self.word = word
        self.citation = citation
        self.facts = facts
        self.notes = notes
    }
}
