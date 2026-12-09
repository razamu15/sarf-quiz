// The words the Quiz sections write that the glossary lacks: a root's letters.

import SarfCore
import SarfQuiz
import Testing
@testable import Awzan

struct QuizWordingTests {
    // MARK: The root's letters

    @Test func theLettersAreTheRootsThreeInOrder() throws {
        let wordSpec = try LexiconWordSpecs.wordSpec("نصر", .i, .chartCell(shape: .madiMalum, slot: .p3ms))
        #expect(wordSpec.rootLetters == ["ن", "ص", "ر"])
    }

    /// A doubled root keeps both of its last letters as tiles.
    @Test func aDoubledRootKeepsItsRepeatedLetter() throws {
        let wordSpec = try LexiconWordSpecs.wordSpec("مدد", .x, .derivedNoun(type: .ismFail))
        #expect(wordSpec.rootLetters == ["م", "د", "د"])
    }

    /// A hamzated root's hamza is a tile of its own.
    @Test func aHamzaIsALetterOfItsOwn() throws {
        let wordSpec = try LexiconWordSpecs.wordSpec("سءل", .i, .chartCell(shape: .madiMalum, slot: .p3ms))
        #expect(wordSpec.rootLetters == ["س", "ء", "ل"])
    }
}
