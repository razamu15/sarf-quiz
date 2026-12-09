// One question answered: the question whole, what was given, the verdict, and when.

import Foundation

/// One answered question. It holds the question whole, so nothing has to be
/// rebuilt to show it again. It is what history saves.
///
///     question    the parse card for تَنْصُرُ
///     given       parse: four rows right, the doer row wrong
///     isCorrect   false
///     answeredAt  2026-11-04 09:30
///
/// Only grade() makes one, so no screen can decide that an answer was right.
///
/// Used by: grade() (makes it), the quiz run, the answer sheet, the tips,
/// Results, the saved answers.
public struct Answer: Hashable, Sendable, Codable {
    public let question: Question
    public let given: GivenAnswer

    /// The verdict for the whole question. A parse card is right only if every
    /// row is; its rows keep their own verdicts in `given`.
    public let isCorrect: Bool

    // CHOICE: handed to grade(), which reads no clock.
    public let answeredAt: Date

    // CHOICE: internal, so only grade() makes an answer.
    // FUTURE FIX, decoding refuses a mismatched saved record: a saved answer whose
    // `given` is not its question's response mode is read back without complaint;
    // decoding should refuse it.
    init(question: Question, given: GivenAnswer, isCorrect: Bool, answeredAt: Date) {
        self.question = question
        self.given = given
        self.isCorrect = isCorrect
        self.answeredAt = answeredAt
    }
}
