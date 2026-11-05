// What the answer sheet says about the word once the answer is in.

/// What the answer sheet shows after grading. It is fixed when the question is
/// made. Tips are not here: they depend on what was answered.
///
///     readings     "she helps / will help" · "you (m) help / will help"
///     explanation  تَنْصُرُ — Form I · فِعْل مُضَارِع · … from نَصَرَ يَنْصُرُ.
///
/// Only SarfQuiz makes one.
///
/// Used by: Question, the answer sheet, Results' miss cards and vocabulary.
public struct Feedback: Hashable, Sendable, Codable {
    // CHOICE: every reading the spelling admits, as a list, not only the drawn
    // cell's: a card that grades هِيَ and أَنْتَ both right reads as both.
    /// The word's English, once for each reading its spelling admits: one for
    /// most words, two for تَنْصُرُ (she, and you). Empty when the word has no
    /// English reading, as some derived nouns don't.
    public let readings: [String]

    /// A paragraph about this word: its whole parse, its citation and its bāb.
    public let explanation: String

    init(readings: [String], explanation: String) {
        self.readings = readings
        self.explanation = explanation
    }
}
