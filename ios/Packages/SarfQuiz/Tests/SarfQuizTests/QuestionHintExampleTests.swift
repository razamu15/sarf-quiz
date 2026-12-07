// The two words a typed question's hint shows: which pair a question gets, and that it is never the answer.

import SarfCore
import Testing
@testable import SarfQuiz

@Suite("Question hint example")
struct QuestionHintExampleTests {
    /// A write-the-word question on this root, in the first form the root is used in.
    private func produceQuestion(on rootKey: String) throws -> Question {
        let root = try #require(try LexiconService.load().root(forKey: rootKey), "\(rootKey) is not in the lexicon")
        return produceQuestion(on: root)
    }

    private func produceQuestion(on root: Root) -> Question {
        Question(
            category: .produce,
            wordSpec: WordSpec(root: root, form: root.recordedForms[0],
                               position: .chartCell(shape: .madiMalum, slot: .p3ms)),
            prompt: .spec(gloss: "a gloss"),
            response: .typed(acceptedWord: "an answer"),
            feedback: Feedback(readings: [], word: "an answer", citation: "a citation", facts: [], notes: []))
    }

    @Test func theTwoPairs() {
        #expect(VowellingExample.darasa == VowellingExample(vowelled: "دَرَسَ", bare: "درس"))
        #expect(VowellingExample.dhahaba == VowellingExample(vowelled: "ذَهَبَ", bare: "ذهب"))
    }

    /// Each pair's bare word is its vowelled word with the ḥarakāt taken off.
    @Test(arguments: [VowellingExample.darasa, .dhahaba])
    func theBareWordIsTheVowelledWordsLetters(example: VowellingExample) {
        let letters = example.vowelled.unicodeScalars.filter { (0x0621...0x064A).contains($0.value) }
        #expect(String(String.UnicodeScalarView(letters)) == example.bare)
    }

    @Test func aQuestionOnAnotherRootGetsDarasa() throws {
        #expect(try produceQuestion(on: "نصر").hintExample == .darasa)
        #expect(try QuestionSamples.produce().hintExample == .darasa)
    }

    /// دَرَسَ is itself a word of د ر س, so a question on it gets ذَهَبَ.
    @Test func aQuestionOnDarasaGetsDhahaba() throws {
        #expect(try produceQuestion(on: "درس").hintExample == .dhahaba)
    }

    /// On every root in the lexicon the pair's letters are not the root's, so neither
    /// word can be the answer.
    @Test func theExampleIsNeverTheQuestionsRoot() throws {
        for root in try LexiconService.load().roots {
            let example = try #require(produceQuestion(on: root).hintExample)
            #expect(example.bare != root.key, "\(root.key)")
        }
    }

    /// Only a typed question has the pair; a question answered by tapping has none.
    @Test func aQuestionNotTypedHasNoExample() throws {
        #expect(try QuestionSamples.parseCard().hintExample == nil)
        #expect(try QuestionSamples.derivedPick().hintExample == nil)
        #expect(try QuestionSamples.derivedKind().hintExample == nil)
        #expect(try QuestionSamples.fromMeaning().hintExample == nil)
    }
}
