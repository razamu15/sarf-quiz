// The hint under the prompt card: the sentence alone, or followed by a ticked vowelled word and a crossed bare one.

import SarfQuiz
import SwiftUI
import Testing
@testable import Awzan

@MainActor
struct QuizAskHintSectionTests {
    private func drawn(_ hint: String, _ example: VowellingExample?) throws -> RenderedView {
        try RenderedView(QuizAskHintSection(hint: hint, example: example).frame(width: 360).background(Midad.ground))
    }

    /// With an example, the tick is in the correct colour and the cross in the wrong one.
    @Test func theExamplesMarksAreTheVerdictColours() throws {
        let line = try drawn("Put a ḥaraka on every letter:", .darasa)
        #expect(line.contains(Midad.correct))
        #expect(line.contains(Midad.wrong))
    }

    /// Without one, the sentence is drawn alone, with no mark.
    @Test func aHintWithNoExampleHasNoMark() throws {
        let line = try drawn("Pick an answer in every row, then tap Check.", nil)
        #expect(!line.contains(Midad.correct))
        #expect(!line.contains(Midad.wrong))
    }
}
