// Parse cards asking the doer one way or the other, built as the maker builds them, for the doer-side tip tests.

import Foundation
import SarfCore
import Testing
@testable import SarfQuiz
@testable import SarfTips

/// Builds a parse card for one chart cell of a lexicon root, asking the doer as
/// one row of pronouns or as Gender, Person and Number, and answers it.
///
///     card("رمي", .i, .mudari, .raf, .p2fs)   →   the card asking تَرْمِينَ
///
/// The pool is maʿrūf, rafʿ and naṣb, with the tenses given, in Forms I and VI,
/// in the sound, doubled and both defective verb types.
///
/// Used by: DoerTipsTests, GenderTipsTests, PersonTipsTests, NumberTipsTests.
struct DoerTipCards {
    private let lexicon: LexiconService
    private let conjugation: ConjugationService
    private let tenses: Set<Tense>
    private let doerQuestionStyle: DoerQuestionStyle

    init(tenses: Set<Tense> = [.madi, .mudari], asking doerQuestionStyle: DoerQuestionStyle = .pronoun) throws {
        lexicon = try LexiconService.load()
        conjugation = try ConjugationService.load()
        self.tenses = tenses
        self.doerQuestionStyle = doerQuestionStyle
    }

    /// The card for this root's maʿrūf word in this cell, asking every live row,
    /// from a seeded source.
    func card(_ key: String, _ form: VerbForm, _ tense: Tense, _ mood: Mood?, _ slot: PronounSlot) throws -> Question {
        let plan = QuizPlan(
            quizType: .identify, tenses: tenses, voices: [.malum], moods: [.raf, .nasb], forms: [.i, .vi],
            verbTypes: [.salim, .mudaaf, .naqisWaw, .naqisYa], derivedNounTypes: Set(DerivedNounType.allCases), length: .fixed(10))
        let pool = WordPool(plan: plan, lexicon: lexicon, conjugation: conjugation)
        let live: [ParseAxisRule]? = switch Relevance(of: pool, droppedForSession: [], doerQuestionStyle: doerQuestionStyle) {
        case .parseCard(let live, _): live
        case .questionKinds:          nil
        }
        let root = try #require(lexicon.root(forKey: key))
        let shape = try #require(ChartShape(tense: tense, voice: .malum, mood: mood))
        let spec = ConjugationSpec(root: root, form: form, shape: shape)
        let word = try #require(conjugation.conjugate(spec, slot: slot), "\(key) \(form.rawValue) has no such word")
        var random = SeededRandomSource(seed: 0)
        return parseQuestion(asking: try #require(live, "a parse plan asks a parse card"),
                             about: DrawnWord(conjugationSpec: spec, slot: slot, word: word), in: pool, using: &random)
    }

    /// The tip for one row, picked as given and every other row right, through
    /// both public calls, which must agree. Nil when the row gets none.
    func tip(_ card: Question, _ axis: ParseAxis, picking picked: Set<OptionKey>) throws -> Tip? {
        let rows = try #require(parseRows(of: card), "a parse card's response is its rows")
        let picks = rightPicks(for: rows).merging([axis: picked]) { _, new in new }
        let answer = grade(card, .parse(picked: picks), answeredAt: Date(timeIntervalSince1970: 0))
        let confusion = try #require(Confusion.all(in: answer).first { $0.category == JudgementCategory(axis) },
                                     "the \(axis) row was missed")
        let tip = Tip.answering(confusion, in: card)
        #expect(Tip.forEachMissedRow(of: answer).map(\.tip) == (tip.map { [$0] } ?? []))
        return tip
    }

    /// The card's word.
    func word(of card: Question) -> String? {
        guard case .word(let text, _) = card.prompt else { return nil }
        return text
    }

    /// The first chip of a row that is not right: a wrong pick the row offers.
    func wrongKey(of card: Question, _ axis: ParseAxis) throws -> OptionKey {
        let rows = try #require(parseRows(of: card))
        let row = try #require(rows.first { $0.axis == axis }, "the card asks no \(axis) row")
        return try #require(row.options.first { !$0.isCorrect }, "the \(axis) row offers no wrong chip").key
    }

    /// The right chips of one row.
    func rightKeys(of card: Question, _ axis: ParseAxis) throws -> Set<OptionKey> {
        let rows = try #require(parseRows(of: card))
        return Set(try #require(rows.first { $0.axis == axis }, "the card asks no \(axis) row").correctKeys)
    }
}
