// The side-by-side's word: the letters that differ in the given ink, the rest uncoloured, in one run of text.

import SwiftUI
import Testing
@testable import Awzan

@MainActor
struct WhySideBySideTests {
    /// يُكْتَبُ with its first and third letters marked: يُ and تَ take the ink, كْ and بُ
    /// keep the foreground, and the word reads whole.
    @Test func theMarkedLettersTakeTheInk() {
        let marked = WhySideBySide.marked("يُكْتَبُ", letters: [0, 2], ink: Midad.correct)
        #expect(String(marked.characters) == "يُكْتَبُ")
        let inked = marked.runs.map { (String(marked[$0.range].characters), $0.swiftUI.foregroundColor) }
        #expect(inked.map(\.0) == ["يُ", "كْ", "تَ", "بُ"])
        #expect(inked.map(\.1) == [Midad.correct, nil, Midad.correct, nil])
    }

    /// No letters marked: the word is one uncoloured run.
    @Test func noLettersMarkedColoursNothing() {
        let marked = WhySideBySide.marked("يَكْتُبُونَ", letters: [], ink: Midad.sign)
        #expect(marked.runs.count == 1)
        #expect(marked.runs.first?.swiftUI.foregroundColor == nil)
    }
}
