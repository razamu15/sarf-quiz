// Write the word stops the app on a word no draw can give: one from a form its root isn't used in, or of a verb with no citation.

import SarfCore
import Testing
@testable import SarfQuiz

// The iOS simulator has no exit tests, so these run only under `swift test` on the Mac.
#if os(macOS)

@Suite("Write the word stops on a word that can't be drawn")
struct ProduceQuestionStopTests {
    /// نصر is not used in Form II, so no word of its Form II is drawn.
    @Test func aWordFromAFormTheRootIsNotUsedInStops() async {
        let result = await #expect(processExitsWith: .failure, observing: [\.standardErrorContent]) {
            let lexicon = try LexiconService.load()
            let root = try #require(lexicon.root(forKey: "نصر"))
            let drawn = DrawnWord(conjugationSpec: ConjugationSpec(root: root, form: .ii, shape: .madiMalum),
                                  slot: .p3ms, word: "نَصَّرَ")
            let plan = QuizPlan(quizType: .produce, tenses: [.madi], voices: [.malum], moods: [.raf], forms: [.i],
                                verbTypes: [.salim], derivedNounTypes: Set(DerivedNounType.allCases), length: .fixed(10))
            _ = produceQuestion(about: drawn, in: WordPool(plan: plan, lexicon: lexicon,
                                                          conjugation: try ConjugationService.load()))
        }
        #expect(standardError(result).contains("نصر is not used in Form II"))
    }

    /// Lafīf has no engine, so its verbs have no citation.
    @Test func aWordOfAVerbWithNoCitationStops() async {
        let result = await #expect(processExitsWith: .failure, observing: [\.standardErrorContent]) {
            let lexicon = try LexiconService.load()
            let root = try #require(lexicon.roots.first { $0.verbType == .lafifMafruq && $0.forms[.i] != nil })
            let drawn = DrawnWord(conjugationSpec: ConjugationSpec(root: root, form: .i, shape: .madiMalum),
                                  slot: .p3ms, word: "وَقَى")
            let plan = QuizPlan(quizType: .produce, tenses: [.madi], voices: [.malum], moods: [.raf], forms: [.i],
                                verbTypes: [.lafifMafruq], derivedNounTypes: Set(DerivedNounType.allCases), length: .fixed(10))
            _ = produceQuestion(about: drawn, in: WordPool(plan: plan, lexicon: lexicon,
                                                          conjugation: try ConjugationService.load()))
        }
        #expect(standardError(result).contains("has a word but no citation"))
    }
}

#endif
