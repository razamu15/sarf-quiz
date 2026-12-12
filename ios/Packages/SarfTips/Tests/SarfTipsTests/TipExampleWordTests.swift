// The words in the pronoun, doer, gender, person, number and form tips are words the app would write itself.

import SarfCore
import Testing
@testable import SarfTips

@Suite("Tip example words")
struct TipExampleWordTests {
    /// Each is a word of a bundled lexicon, vowel for vowel. An entry can hold a
    /// particle, لَنْ يَكْتُبَا, or a past with its present, آخَذَ يُؤَاخِذُ.
    @Test func everyExampleIsAnEngineWord() throws {
        let rows = ["pronoun-", "doer-", "gender-", "person-", "number-", "form-"]
        let tips = TipBook.bundled.tips.values.filter { tip in rows.contains { tip.id.hasPrefix($0) } }
        let engineWords = try Self.engineWords()
        var examples = 0
        for tip in tips {
            let words = (tip.arabicExample ?? "").split(separator: " ").filter { !["·", "لَنْ", "لَمْ"].contains($0) }
            for word in words {
                examples += 1
                // Asked outside the check, which would print every engine word when it fails.
                let isEngineWord = engineWords.contains(String(word))
                #expect(isEngineWord, "\(tip.id): \(word)")
            }
        }
        #expect(examples > tips.count)
    }

    private static func engineWords() throws -> Set<String> {
        let conjugation = try ConjugationService.load()
        var words: Set<String> = []
        for lexicon in [BundledLexicon.engineReferenceSet, .importedLexicon] {
            for root in try LexiconService.load(lexicon).roots {
                for form in root.recordedForms {
                    for shape in ChartShape.all {
                        words.formUnion(shape.tense.slots.compactMap { slot in
                            conjugation.conjugate(ConjugationSpec(root: root, form: form, shape: shape), slot: slot)
                        })
                    }
                }
            }
        }
        return words
    }
}
