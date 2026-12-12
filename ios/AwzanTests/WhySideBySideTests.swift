// The side-by-side's word: the letters that differ in the given ink, the rest uncoloured, in one run of text.

import SwiftUI
import Testing
@testable import Awzan

@MainActor
struct WhySideBySideTests {
    /// يُكْتَبُ with its first and third letters marked: يُ and تَ take the ink, كْ and بُ
    /// keep the foreground, and the word reads whole.
    @Test func theMarkedLettersTakeTheInk() {
        let marked = WhySideBySide.marked(WhyCardWord(particle: nil, word: "يُكْتَبُ", differingLetters: [0, 2]),
                                          ink: Midad.correct)
        #expect(String(marked.characters) == "يُكْتَبُ")
        let inked = marked.runs.map { (String(marked[$0.range].characters), $0.swiftUI.foregroundColor) }
        #expect(inked.map(\.0) == ["يُ", "كْ", "تَ", "بُ"])
        #expect(inked.map(\.1) == [Midad.correct, nil, Midad.correct, nil])
    }

    /// No letters marked: the word is one uncoloured run.
    @Test func noLettersMarkedColoursNothing() {
        let marked = WhySideBySide.marked(WhyCardWord(particle: nil, word: "يَكْتُبُونَ", differingLetters: []),
                                          ink: Midad.sign)
        #expect(marked.runs.count == 1)
        #expect(marked.runs.first?.swiftUI.foregroundColor == nil)
    }

    /// A particle goes before its word uncoloured, and the letters are still counted in the word.
    @Test func aParticleIsNotColoured() {
        let marked = WhySideBySide.marked(WhyCardWord(particle: "لَنْ", word: "يَكْتُبَ", differingLetters: [3]),
                                          ink: Midad.sign)
        #expect(String(marked.characters) == "لَنْ يَكْتُبَ")
        let inked = marked.runs.filter { $0.swiftUI.foregroundColor == Midad.sign }
        #expect(inked.map { String(marked[$0.range].characters) } == ["بَ"])
    }
}
