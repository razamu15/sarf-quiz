// The welcome screen's word: the conjugation service makes كَتَبُوا from it, and a real parse card of that word, asking the doer as gender, person and number, agrees with its facts and its word pair.

import Foundation
import SarfCore
import Testing
@testable import SarfQuiz

@Suite("The welcome screen's example word")
struct GenderPickExampleTests {
    private let lexicon: LexiconService
    private let conjugation: ConjugationService
    private let example = GenderPickExample.katabu

    init() throws {
        lexicon = try LexiconService.load()
        conjugation = try ConjugationService.load()
    }

    @Test func itsWordIsKatabu() throws {
        let root = try #require(lexicon.root(forKey: example.rootKey))
        #expect(example.word(root: root, conjugation: conjugation) == "كَتَبُوا")
    }

    /// Its facts are the right chips of a real card's rows, in the card's row order. The
    /// card's Form, Iʿrāb and Voice rows are left out of the example.
    @Test func itsFactsAreTheRightChipsOfARealCard() throws {
        let rows = try #require(parseRows(of: try card()), "a parse card's response is its rows")
        let shownAxes: Set<ParseAxis> = [.tense, .gender, .person, .number]
        #expect(rows.filter { shownAxes.contains($0.axis) }.map(\.correctKeys) == example.factKeys.map { [$0] })
        #expect(example.factKeys == [.tense(.madi), .grammaticalGender(.masculine), .grammaticalPerson(.third),
                                     .grammaticalNumber(.plural)])
        #expect(example.genderPicked == .feminine)
    }

    /// The two words the welcome sets side by side are the ones the Explain card shows for
    /// a card of كَتَبُوا with the example's pick on its Gender row.
    @Test func itsWordPairIsTheOneTheExplainCardShows() throws {
        let root = try #require(lexicon.root(forKey: example.rootKey))
        let pair = try #require(example.pickedWordPair(root: root, conjugation: conjugation))
        #expect(pair.pickedWord == "كَتَبْنَ")
        #expect(pair.cardWord == "كَتَبُوا")
        #expect(!pair.pickedWordDiffering.isEmpty && !pair.cardWordDiffering.isEmpty)
        let answer = try graded(try card(), genderPicked: example.genderPicked)
        #expect(answer.wrongPickWords(in: .gender, root: root, conjugation: conjugation)
                == WrongPickWords(pickedWord: .word(pair, after: nil), cardWord: "كَتَبُوا", cardWordAfter: nil))
    }

    // MARK: Helpers

    /// A real parse card of the example's word that asks the doer as gender, person and
    /// number, drawn from a plan of every tense, voice and mood.
    private func card() throws -> Question {
        let plan = QuizPlan(
            quizType: .identify, tenses: [.madi, .mudari, .amr], voices: [.malum, .majhul], moods: [.raf, .nasb, .jazm],
            forms: [.i], verbTypes: [.salim], derivedNounTypes: Set(DerivedNounType.allCases), length: .fixed(10))
        let pool = WordPool(plan: plan, lexicon: lexicon, conjugation: conjugation)
        let relevance = Relevance(of: pool, droppedForSession: [], doerQuestionStyle: .genderPersonNumber)
        let live: [ParseAxisRule]? = switch relevance {
        case .parseCard(let live, _): live
        case .questionKinds:          nil
        }
        let root = try #require(lexicon.root(forKey: example.rootKey))
        let spec = ConjugationSpec(root: root, form: example.form, shape: example.shape)
        let word = try #require(conjugation.conjugate(spec, slot: example.slot))
        var random = SeededRandomSource(seed: 0)
        return parseQuestion(asking: try #require(live, "a parse plan asks a parse card"),
                             about: DrawnWord(conjugationSpec: spec, slot: example.slot, word: word), in: pool,
                             using: &random)
    }

    /// The card graded with `gender` alone picked on the Gender row and every other row right.
    private func graded(_ card: Question, genderPicked gender: GrammaticalGender) throws -> Answer {
        let rows = try #require(parseRows(of: card), "a parse card's response is its rows")
        let picks = rightPicks(for: rows).merging([.gender: [OptionKey.grammaticalGender(gender)]]) { _, new in new }
        return grade(card, .parse(picked: picks), answeredAt: Date(timeIntervalSince1970: 0))
    }
}
