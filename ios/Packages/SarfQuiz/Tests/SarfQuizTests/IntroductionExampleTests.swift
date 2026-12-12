// The welcome screen's word: the conjugation service makes يَكْتُبُونَ from it, and a real parse card of that word gets the example's tip and word pair for the example's pick on the Iʿrāb row.

import Foundation
import SarfCore
import Testing
@testable import SarfQuiz

@Suite("The welcome screen's example word")
struct IntroductionExampleTests {
    private let lexicon: LexiconService
    private let conjugation: ConjugationService
    private let example = IntroductionExample.yaktubuna

    init() throws {
        lexicon = try LexiconService.load()
        conjugation = try ConjugationService.load()
    }

    @Test func itsWordIsYaktubuna() throws {
        let root = try #require(lexicon.root(forKey: example.rootKey))
        #expect(example.word(root: root, conjugation: conjugation) == "يَكْتُبُونَ")
    }

    /// The Iʿrāb state it names is the chart's own mood, and the state it picks is another.
    @Test func itsIrabStateIsItsChartsMood() {
        #expect(example.shape.mood == .raf)
        #expect(example.irabState == .raf)
        #expect(example.irabStatePicked == .nasb)
    }

    /// The tip the welcome shows is the one the quiz gives: a card of يَكْتُبُونَ with
    /// the example's pick on its Iʿrāb row gets it through the public lookup. Majzūm
    /// gets the same tip.
    @Test func itsTipIsTheOneTheIrabRowGives() throws {
        let card = try card()
        #expect(try irabTip(card, picked: [example.irabStatePicked]) == example.irabTip)
        #expect(try irabTip(card, picked: [.jazm]) == example.irabTip)
        #expect(example.irabTip.english == "The nūn at the end means marfūʿ. Manṣūb and majzūm both drop it.")
    }

    /// The two words the welcome sets side by side are the ones the Explain card would show
    /// for a card of يَكْتُبُونَ with the example's pick on its Iʿrāb row; the card alone
    /// puts لَنْ before the picked one.
    @Test func itsWordPairIsTheOneTheWhyCardShows() throws {
        let root = try #require(lexicon.root(forKey: example.rootKey))
        let pair = try #require(example.pickedWordPair(root: root, conjugation: conjugation))
        #expect(pair.pickedWord == "يَكْتُبُوا")
        #expect(pair.cardWord == "يَكْتُبُونَ")
        #expect(!pair.pickedWordDiffering.isEmpty && !pair.cardWordDiffering.isEmpty)
        let answer = try graded(try card(), irabPicked: [example.irabStatePicked])
        #expect(answer.wrongPickWords(in: .mood, root: root, conjugation: conjugation)
                == WrongPickWords(pickedWord: .word(pair, after: .lan), cardWord: "يَكْتُبُونَ", cardWordAfter: nil))
    }

    // MARK: Helpers

    /// A real parse card of the example's word, drawn from a plan of every present mood.
    private func card() throws -> Question {
        let plan = QuizPlan(
            quizType: .identify, tenses: [.madi, .mudari, .amr], voices: [.malum, .majhul], moods: [.raf, .nasb, .jazm],
            forms: [.i], verbTypes: [.salim], derivedNounTypes: Set(DerivedNounType.allCases), length: .fixed(10))
        let pool = WordPool(plan: plan, lexicon: lexicon, conjugation: conjugation)
        let live: [ParseAxisRule]? = switch Relevance(of: pool, droppedForSession: []) {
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

    /// The card graded with `states` picked on the Iʿrāb row and every other row right.
    private func graded(_ card: Question, irabPicked states: Set<IrabState>) throws -> Answer {
        let rows = try #require(parseRows(of: card), "a parse card's response is its rows")
        let picks = rightPicks(for: rows).merging([.mood: Set(states.map { OptionKey.irabState($0) })]) { _, new in new }
        return grade(card, .parse(picked: picks), answeredAt: Date(timeIntervalSince1970: 0))
    }

    /// The Iʿrāb row's tip with `states` picked there and every other row right.
    private func irabTip(_ card: Question, picked states: Set<IrabState>) throws -> Tip? {
        let answer = try graded(card, irabPicked: states)
        let confusion = try #require(Confusion.all(in: answer).first { $0.category == .mood }, "the Iʿrāb row was missed")
        return Tip.answering(confusion, in: card)
    }
}
