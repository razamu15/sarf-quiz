// A parse card's right answers depend on the letters shown, not on which mood's chart the word was drawn from.
//
// CHOICE: the Iʿrāb, Voice and doer rows alone, and one cell from each chart that spells a word, so every verb is
// reached in under a minute. The Gender, Person and Number rows read the doer row's pronouns.

import SarfCore
import Testing
@testable import SarfQuiz

@Suite("Equal spellings get equal answers")
struct ParseRowsForEqualSpellingsTests {
    /// Every verb of the lexicon, in a quiz of every present chart: a word two
    /// charts spell gets the same right answers from each.
    @Test func theRightAnswersDoNotDependOnTheChartDrawnFrom() throws {
        let everything = SplitDoerSamples.everything
        let pool = try SplitDoerSamples.pool(QuizPlan(
            quizType: .identify, tenses: [.mudari], voices: everything.voices, moods: everything.moods,
            forms: everything.forms, verbTypes: everything.verbTypes, derivedNounTypes: everything.derivedNounTypes,
            length: everything.length))
        let rules = ParseAxisRule.all.filter { [.mood, .voice, .doer].contains($0.axis) }
        var sharedByTwoPronouns = 0
        for verb in pool.candidates {
            // One cell of each chart, by the word it spells.
            var drawnBySpelling: [String: [DrawnWord]] = [:]
            for shape in pool.charts {
                let spec = ConjugationSpec(root: verb.root, form: verb.form, shape: shape)
                let words = shape.tense.slots.compactMap { slot in
                    pool.conjugation.conjugate(spec, slot: slot).map { DrawnWord(conjugationSpec: spec, slot: slot, word: $0) }
                }
                for (word, cells) in Dictionary(grouping: words, by: \.word) {
                    drawnBySpelling[word, default: []].append(cells[0])
                }
            }
            for (word, cells) in drawnBySpelling where cells.count > 1 {
                if Set(cells.map(\.slot)).count > 1 { sharedByTwoPronouns += 1 }
                let rightByCell = cells.map { drawn in
                    var random = SeededRandomSource(seed: 1)
                    return rules.map { Set($0.row(for: drawn, in: pool, using: &random).correctKeys) }
                }
                #expect(Set(rightByCell).count == 1,
                        "\(verb.root.key) \(verb.form): \(word), drawn as \(cells.map(\.slot))")
            }
        }
        // Words spelt by one pronoun in one mood and another in another, تَرْمِي, are among them.
        #expect(sharedByTwoPronouns > 0)
    }
}
