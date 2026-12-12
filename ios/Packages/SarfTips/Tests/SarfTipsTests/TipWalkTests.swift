// Every mistake on every word of the shipped lexicons looked up in the book: no hole, and no word where the book says none lands.

import SarfCore
import SarfQuiz
import Testing
@testable import SarfTips

@Suite("The tip book on every real word")
struct TipWalkTests {
    /// Each mistake reaches a box, and never one that says no word lands there. A
    /// lookup asking for a cell the book lacks stops this test.
    @Test func noWordLandsWhereTheBookSaysNoneDoes() throws {
        var landings = 0
        var wrong: [String] = []
        let mistakes = try RealMistakes { confusion, question in
            landings += 1
            let box = TipBook.bundled.cell(for: TipMistake(confusion, in: question)).box(for: question.wordSpec)
            if box == nil || box == .noTip(.noWords) { wrong.append("\(question.wordSpec), \(confusion)") }
        }
        for lexicon in [BundledLexicon.engineReferenceSet, .importedLexicon] {
            mistakes.walk(try LexiconService.load(lexicon))
        }
        #expect(landings > 100_000)
        #expect(wrong.isEmpty, "\(wrong.count) mistakes land where no word should, such as \(wrong.prefix(3))")
    }
}
