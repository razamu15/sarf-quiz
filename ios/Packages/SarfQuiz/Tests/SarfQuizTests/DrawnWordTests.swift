// A drawn word: its chart cell, the word the engine wrote, and the same cell as keys.

import SarfCore
import Testing
@testable import SarfQuiz

/// تَنْصُرُ: نصر in Form I, present active marfūʿ, she.
///
/// Used by: the tests below.
private func taNsuru() throws -> DrawnWord {
    let nasara = try #require(try LexiconService.load().root(forKey: "نصر"), "نصر is not in the lexicon")
    return DrawnWord(
        conjugationSpec: ConjugationSpec(root: nasara, form: .i, shape: .mudariMalumRaf),
        slot: .p3fs, word: "تَنْصُرُ")
}

@Suite("Drawn words")
struct DrawnWordTests {
    @Test func aDrawnWordIsItsCellAndItsWord() throws {
        let drawn = try taNsuru()
        #expect(drawn.conjugationSpec.root.key == "نصر")
        #expect(drawn.conjugationSpec.form == .i)
        #expect(drawn.conjugationSpec.shape == .mudariMalumRaf)
        #expect(drawn.slot == .p3fs)
        #expect(drawn.word == "تَنْصُرُ")
    }

    /// The sample is a real cell: the service writes the same word there.
    @Test func theSampleIsWhatTheServiceWrites() throws {
        let drawn = try taNsuru()
        #expect(try ConjugationService.load().conjugate(drawn.conjugationSpec, slot: drawn.slot) == drawn.word)
    }

    /// A question made from the drawn word names its cell by keys, bāb included.
    @Test func itsWordSpecIsTheCellAsKeys() throws {
        let drawn = try taNsuru()
        #expect(drawn.wordSpec == WordSpec(
            root: drawn.conjugationSpec.root, form: .i,
            position: .chartCell(shape: .mudariMalumRaf, slot: .p3fs)))
        #expect(drawn.wordSpec.rootKey == "نصر")
        #expect(drawn.wordSpec.verbType == .salim)
        #expect(drawn.wordSpec.bab == .au)
    }
}
