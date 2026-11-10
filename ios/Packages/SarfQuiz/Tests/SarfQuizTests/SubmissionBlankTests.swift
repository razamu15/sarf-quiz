// A question comes on screen with nothing picked or typed, in its own response mode.

import Testing
@testable import SarfQuiz

@Suite("A blank submission")
struct SubmissionBlankTests {
    /// Each response mode starts blank in the same mode: no option, an empty field, no row picked.
    @Test func eachModeStartsBlankInItsOwnMode() throws {
        #expect(Submission(blankFor: try QuestionSamples.fromMeaning().response) == .choice(picked: []))
        #expect(Submission(blankFor: try QuestionSamples.derivedKind().response) == .choice(picked: []))
        #expect(Submission(blankFor: try QuestionSamples.produce().response) == .typed(text: ""))
        #expect(Submission(blankFor: try QuestionSamples.parseCard().response) == .parse(picked: [:]))
    }
}
