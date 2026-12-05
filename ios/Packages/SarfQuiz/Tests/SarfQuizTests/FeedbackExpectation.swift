// One check for every part of a question's feedback besides its readings.

import Testing
@testable import SarfQuiz

/// Checks a question's feedback says this word, this citation, these facts in this order and these notes.
///
///     expectFeedback(question.feedback, word: "تَنْصُرُ", citation: "نَصَرَ يَنْصُرُ", facts: [.formI, …])
///
/// Used by: the six builders' tests.
func expectFeedback(_ feedback: Feedback, word: String, citation: String, facts: [FeedbackFact],
                    notes: [String] = [], sourceLocation: SourceLocation = #_sourceLocation) {
    #expect(feedback.word == word, sourceLocation: sourceLocation)
    #expect(feedback.citation == citation, sourceLocation: sourceLocation)
    #expect(feedback.facts == facts, sourceLocation: sourceLocation)
    #expect(feedback.notes == notes, sourceLocation: sourceLocation)
}
