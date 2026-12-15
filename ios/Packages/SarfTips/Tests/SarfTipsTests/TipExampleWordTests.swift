// The words in the tips' examples are words the app would write itself.

import SarfCore
import Testing
@testable import SarfTips

@Suite("Tip example words")
struct TipExampleWordTests {
    /// Each is a word of the pattern root ف ع ل or of a bundled lexicon, vowel for vowel. An entry can hold a
    /// particle, لَنْ يَفْعُلَا, or a past with its present, آخَذَ يُؤَاخِذُ.
    @Test func everyExampleIsAnEngineWord() throws {
        let tips = TipBook.bundled.tips.values
        let engineWords = try Self.patternWords().union(Self.lexiconWords())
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

    /// The ism āla's patterns on ف ع ل. The engine has no rule for a tool noun, it reads the one a verb has
    /// from the lexicon, so these are named here.
    private static let toolNounPatterns: Set<String> = ["مِفْعَال", "مِفْعَل", "مِفْعَلَة"]

    /// Every word of ف ع ل: each form, each bāb of Form I, every chart and every derived noun.
    private static func patternWords() throws -> Set<String> {
        let conjugation = try ConjugationService.load()
        var words = toolNounPatterns
        for form in VerbForm.allCases {
            for bab in form == .i ? Bab.allCases.map(Optional.some) : [nil] {
                let root = ConjugationService.waznRoot(form: form, bab: bab)
                words.formUnion(Self.words(of: root, in: form, conjugation))
            }
        }
        return words
    }

    private static func lexiconWords() throws -> Set<String> {
        let conjugation = try ConjugationService.load()
        var words: Set<String> = []
        for lexicon in [BundledLexicon.engineReferenceSet, .importedLexicon] {
            for root in try LexiconService.load(lexicon).roots {
                for form in root.recordedForms {
                    words.formUnion(Self.words(of: root, in: form, conjugation))
                }
            }
        }
        return words
    }

    /// Every word the engine writes for one root in one form: each chart, then each derived noun.
    ///
    /// Used by: patternWords and lexiconWords.
    private static func words(of root: Root, in form: VerbForm, _ conjugation: ConjugationService) -> Set<String> {
        var words: Set<String> = []
        for shape in ChartShape.all {
            words.formUnion(shape.tense.slots.compactMap { slot in
                conjugation.conjugate(ConjugationSpec(root: root, form: form, shape: shape), slot: slot)
            })
        }
        words.formUnion(DerivedNounType.allCases.compactMap { conjugation.derivedNoun(root, form: form, type: $0) })
        return words
    }
}
