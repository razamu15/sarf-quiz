// Parse cards for the tip lookup's tests, built as the maker builds them, and answers to them.

import Foundation
import SarfCore
import Testing
@testable import SarfQuiz
@testable import SarfTips

/// Builds a parse card for one chart cell of a lexicon root, and answers it.
///
///     card("كتب", .iv, .madi, .majhul, nil, .p3ms)   →   the card asking أُكْتِبَ
///
/// Used by: TipMistakeTests, TipLookupTests, VoiceTipsTests.
struct TipCards {
    private let lexicon: LexiconService
    private let conjugation: ConjugationService

    /// Past and present, both voices, rafʿ and naṣb, in the forms and verb types
    /// the tests ask. Naṣb is in so أُكْتِبَ is also لَنْ أُكْتِبَ.
    private let plan = QuizPlan(
        quizType: .identify, tenses: [.madi, .mudari], voices: [.malum, .majhul], moods: [.raf, .nasb],
        forms: [.i, .iii, .iv, .viii], verbTypes: [.salim, .mudaaf, .mithalWaw, .mithalYa, .ajwafWaw, .ajwafYa, .naqisWaw, .naqisYa], derivedNounTypes: Set(DerivedNounType.allCases), length: .fixed(10))

    init() throws {
        lexicon = try LexiconService.load()
        conjugation = try ConjugationService.load()
    }

    /// The card for this root's word in this cell, asking every live row, from a
    /// seeded source.
    func card(_ key: String, _ form: VerbForm, _ tense: Tense, _ voice: Voice, _ mood: Mood?,
              _ slot: PronounSlot) throws -> Question {
        let pool = WordPool(plan: plan, lexicon: lexicon, conjugation: conjugation)
        let live: [ParseAxisRule]? = switch Relevance(of: pool, droppedForSession: [], doerQuestionStyle: .pronoun) {
        case .parseCard(let live, _): live
        case .questionKinds:          nil
        }
        let root = try #require(lexicon.root(forKey: key))
        let shape = try #require(ChartShape(tense: tense, voice: voice, mood: mood))
        let spec = ConjugationSpec(root: root, form: form, shape: shape)
        let word = try #require(conjugation.conjugate(spec, slot: slot), "\(key) \(form.rawValue) has no such word")
        var random = SeededRandomSource(seed: 0)
        return parseQuestion(asking: try #require(live, "a parse plan asks a parse card"),
                             about: DrawnWord(conjugationSpec: spec, slot: slot, word: word), in: pool, using: &random)
    }

    /// The card answered right on every row but those given.
    func answer(_ card: Question, picking changed: [ParseAxis: Set<OptionKey>] = [:]) throws -> Answer {
        let rows = try #require(parseRows(of: card), "a parse card's response is its rows")
        let picks = rightPicks(for: rows).merging(changed) { _, new in new }
        return grade(card, .parse(picked: picks), answeredAt: Date(timeIntervalSince1970: 0))
    }

    /// The card's word.
    func word(of card: Question) -> String? {
        guard case .word(let text, _) = card.prompt else { return nil }
        return text
    }
}
