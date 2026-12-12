// The words in the doer, gender, person and number tips are words the app would write itself.

import SarfCore
import Testing
@testable import SarfTips

@Suite("Tip example words")
struct TipExampleWordTests {
    /// Each is a word of a bundled lexicon, vowel for vowel, once its لَنْ is off.
    @Test func everyExampleIsAnEngineWord() throws {
        let rows = ["doer-", "gender-", "person-", "number-"]
        let tips = TipBook.bundled.tips.values.filter { tip in rows.contains { tip.id.hasPrefix($0) } }
        let engineWords = try Self.engineWords()
        var examples = 0
        for tip in tips {
            for example in (tip.arabicExample ?? "").split(separator: " · ") {
                examples += 1
                let word = example.hasPrefix("لَنْ ") ? example.dropFirst("لَنْ ".count) : example
                #expect(engineWords.contains(String(word)), "\(tip.id): \(example)")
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
