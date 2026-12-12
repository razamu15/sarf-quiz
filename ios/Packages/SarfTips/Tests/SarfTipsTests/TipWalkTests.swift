// Every mistake on every word of the shipped lexicons looked up in the book: no hole, no word where the book says none lands, and no gap that isn't one.

import SarfCore
import SarfQuiz
import Testing
@testable import SarfTips

@Suite("The tip book on every real word")
struct TipWalkTests {
    /// Each mistake reaches a box, and never one that says no word lands there. Each
    /// box that says no one has written its tip is reached, so every gap is a real one.
    /// A lookup asking for a cell the book lacks stops this test.
    @Test func theBookKnowsWhereWordsLand() throws {
        let named = try BookWithNamedGaps()
        var landings = 0
        var landedOnNoWords: [String] = []
        var gapsReached: Set<String> = []
        let mistakes = try RealMistakes { confusion, question in
            landings += 1
            switch named.book.cell(for: TipMistake(confusion, in: question)).box(for: question.wordSpec) {
            case .tip(let id):
                if BookWithNamedGaps.isGap(id) { gapsReached.insert(id) }
            // The written-the-same table has no box at all for pronouns no one has written a tip for together.
            case .noTip(.notWritten):
                break
            case .noTip(.noWords), .split, nil:
                landedOnNoWords.append("\(question.wordSpec), \(confusion)")
            }
        }
        for lexicon in [BundledLexicon.engineReferenceSet, .importedLexicon] {
            mistakes.walk(try LexiconService.load(lexicon))
        }
        #expect(landings > 100_000)
        #expect(landedOnNoWords.isEmpty,
                "\(landedOnNoWords.count) mistakes land where no word should, such as \(landedOnNoWords.prefix(3))")
        let falseGaps = named.gaps.subtracting(gapsReached)
        #expect(falseGaps.isEmpty, "\(falseGaps.count) boxes say not written and no word lands there: \(falseGaps.sorted().prefix(5))")
    }
}
