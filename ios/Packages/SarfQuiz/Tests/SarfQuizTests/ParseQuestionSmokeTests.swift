// The parse card's assertions from web-prototype/test/smoke.mjs, ported as they are: what every built card carries.
//
// Each check keeps its smoke.mjs message.
//
// CHOICE: smoke.mjs builds its cards through the quiz run (`buildQuiz`, `buildDrill`); here each card is the parse
// entry's, asking relevance's live rows, from a seeded source. What the run adds, the count and the recent-question
// window, is the run's to check. The drills are written out as pools.

import Foundation
import SarfCore
import Testing
@testable import SarfQuiz

private let answeredAt = Date(timeIntervalSince1970: 1_793_784_600)   // 2026-11-04 09:30 UTC

/// The playable types under smoke.mjs's shipped gate: every type but mahmūz and lafīf.
///
/// Used by: the drill tests below.
private let playableTypes: [VerbType] = [.salim, .mudaaf, .mithalWaw, .mithalYa, .ajwafWaw, .ajwafYa,
                                         .naqisWaw, .naqisYa]

@Suite("Parse cards, as smoke.mjs checks them")
struct ParseQuestionSmokeTests {
    private let lexicon: LexiconService
    private let conjugation: ConjugationService

    init() throws {
        lexicon = try LexiconService.load()
        conjugation = try ConjugationService.load()
    }

    /// The pool the JS's `poolOf` makes for this parse plan. Used by: the tests below.
    private func poolOf(tenses: Set<Tense>, voices: Set<Voice>, moods: Set<Mood>, forms: Set<VerbForm>,
                        verbTypes: Set<VerbType>) -> WordPool {
        WordPool(plan: QuizPlan(quizType: .identify, tenses: tenses, voices: voices, moods: moods, forms: forms,
                                verbTypes: verbTypes, length: .fixed(10)),
                 lexicon: lexicon, conjugation: conjugation)
    }

    /// The rows relevance says the pool asks. Used by: cards(_:from:), the tests below.
    private func liveRows(of pool: WordPool) throws -> [ParseAxisRule] {
        guard case .parseCard(let live, _) = Relevance(of: pool, droppedForSession: []) else {
            Issue.record("a parse plan's relevance is a parse card's")
            return []
        }
        return live
    }

    /// This many cards from the pool, each asking its live rows, as `buildQuiz` would deal them.
    /// Used by: the tests below.
    private func cards(_ count: Int, from pool: WordPool, seed: UInt64 = 0) throws -> [Question] {
        let live = try liveRows(of: pool)
        var random = SeededRandomSource(seed: seed)
        return try (0..<count).map { _ in try #require(parseQuestion(asking: live, from: pool, using: &random)) }
    }

    // MARK: The plan's charts

    @Test("identify honours the plan charts")
    func identifyHonoursThePlanCharts() throws {
        let qs = try cards(20, from: poolOf(tenses: [.madi], voices: [.malum], moods: [], forms: [.i],
                                            verbTypes: [.salim]))
        #expect(qs.count == 20 && qs.allSatisfy { $0.wordSpec.shape == .madiMalum },
                "identify honours the plan charts")
        #expect(qs.allSatisfy { $0.category == .parse },
                "identify asks exactly one kind of question now — the parse card (D-72)")
        #expect(qs.allSatisfy { (parseRows(of: $0) ?? []).allSatisfy { ParseAxis.allCases.contains($0.axis) } },
                "every row on a parse card is one of the five declared axes")
    }

    // MARK: Relevance, on the cards

    /// A retired axis is absent, not shown and ignored.
    @Test("a one-form muḍāriʿ-only quiz asks the doer row and nothing else")
    func aNarrowQuizAsksTheDoerRowAlone() throws {
        let qs = try cards(40, from: poolOf(tenses: [.mudari], voices: [.malum], moods: [.raf], forms: [.i],
                                            verbTypes: [.salim]))
        #expect(qs.count == 40 && qs.allSatisfy { parseRows(of: $0)?.map(\.axis) == [.doer] },
                "a one-form muḍāriʿ-only quiz asks the doer row and nothing else")
    }

    /// The bāb is no longer drilled: every parse card's explanation names it.
    @Test("the bāb is taught in every parse card explanation instead")
    func theBabIsTaughtInEveryExplanation() throws {
        let card = try cards(6, from: poolOf(tenses: [.madi], voices: [.malum], moods: [], forms: [.i],
                                             verbTypes: [.salim]))
        #expect(card.allSatisfy {
            $0.feedback.explanation.contains("follows") || $0.feedback.explanation.contains("takes no bāb")
        }, "the bāb is taught in every parse card explanation instead")
    }

    // MARK: No particle on the card

    /// The particle belongs where the English reading is what is matched; on the
    /// iʿrāb row it would hand over the answer.
    @Test("no identify question shows a particle — it would give the iʿrāb away")
    func noParseCardShowsAParticle() throws {
        let qs = try cards(40, from: poolOf(tenses: [.madi, .mudari], voices: [.malum, .majhul],
                                            moods: [.raf, .nasb, .jazm], forms: [.i, .ii, .iv], verbTypes: [.salim]))
        let wordsShown = qs.compactMap { question -> String? in
            guard case .word(let text, _) = question.prompt else { return nil }
            return text
        }
        #expect(wordsShown.count == 40)
        #expect(wordsShown.allSatisfy { !$0.hasPrefix("لَنْ ") && !$0.hasPrefix("لَمْ ") },
                "no identify question shows a particle — it would give the iʿrāb away")
    }

    // MARK: Storage round trip

    /// smoke.mjs's twelve cards, past and present, maʿrūf, marfūʿ, Forms I and II, each answered with every
    /// row's right chips, and each answer as it reads back from its saved JSON.
    /// Used by: the two storage tests below.
    private func storedAnswers() throws -> [(answer: Answer, revived: Answer)] {
        let qs = try cards(12, from: poolOf(tenses: [.madi, .mudari], voices: [.malum], moods: [.raf],
                                            forms: [.i, .ii], verbTypes: [.salim]))
        return try qs.map { q in
            let answer = grade(q, .parse(picked: rightPicks(for: try #require(parseRows(of: q)))),
                               answeredAt: answeredAt)
            return (answer, try SavedJSON.decode(Answer.self, from: try SavedJSON.encode(answer)))
        }
    }

    @Test("answering every row correctly grades the card correct")
    func answeringEveryBuiltRowRightGradesTheCardRight() throws {
        let stored = try storedAnswers()
        #expect(stored.count == 12 && stored.allSatisfy(\.answer.isCorrect),
                "answering every row correctly grades the card correct")
    }

    /// An answer holds its whole question and is saved as it is, so every field must survive JSON.
    @Test("a parse Answer survives the round trip to storage WITH its per-axis parts")
    func aBuiltCardsAnswerSurvivesTheRoundTrip() throws {
        let stored = try storedAnswers()
        // A row's wanted chips are its question row's right chips; the judgement doesn't repeat them.
        #expect(stored.allSatisfy { answer, revived in
            revived.isCorrect == answer.isCorrect && rowJudgements(of: revived) == rowJudgements(of: answer)
                && parseRows(of: revived.question)?.map(\.correctKeys)
                    == parseRows(of: answer.question)?.map(\.correctKeys)
        }, "a parse Answer survives the round trip to storage WITH its per-axis parts")
        #expect(stored.allSatisfy { _, revived in
            guard let rows = parseRows(of: revived.question) else { return false }
            return !rows.isEmpty && rows.allSatisfy { !$0.correctKeys.isEmpty }
        }, "every stored axis row keeps its answer key — a Set would serialise to {}")
        // CHOICE: "no flat given/expected" is read as: the answer saves its question, one judgement per row, its
        // verdict and its time, and no list beside them.
        let savedFields = try stored.map { stored in
            let json = Data(try SavedJSON.encode(stored.answer).utf8)
            return try #require(JSONSerialization.jsonObject(with: json) as? [String: Any]).keys.sorted()
        }
        #expect(stored.allSatisfy { rowJudgements(of: $0.revived)?.count == parseRows(of: $0.answer.question)?.count }
                && savedFields.allSatisfy { $0 == ["answeredAt", "given", "isCorrect", "question"] },
                "a parse Answer stores no flat given/expected — the answer is per row, and one flat list would be a second source of truth")
        // CHOICE: "still knows what it asked" is read off the category and the prompt: the ask is the glossary's,
        // read off the category.
        #expect(stored.allSatisfy { answer, revived in
            guard case .word = revived.question.prompt else { return false }
            return revived.question.category == .parse && revived.question.prompt == answer.question.prompt
        }, "a stored question still knows what card it was and what it asked")
        #expect(stored.allSatisfy { answer, revived in
            guard let rows = parseRows(of: revived.question) else { return false }
            return rows.allSatisfy { !$0.options.isEmpty }
                && rows.map(\.options) == parseRows(of: answer.question)?.map(\.options)
        }, "a stored card still carries the options every row offered — Q21 needs them")
        #expect(stored.allSatisfy { answer, revived in
            parseRows(of: revived.question)?.map(\.selectionRule)
                == parseRows(of: answer.question)?.map(\.selectionRule)
        }, "and each row still says whether it was one-of or all-that-apply")
        // Root, form, verb type, bāb, chart and slot: the columns the stats slice by.
        #expect(stored.allSatisfy { answer, revived in
            revived.question.wordSpec == answer.question.wordSpec && revived.question.wordSpec.slot != nil
        }, "a stored identity carries every column the stats queries group by")
    }

    // MARK: The parse card's load-bearing invariants

    /// The plan the JS's invariants block draws its 60 cards from. Used by: the tests below.
    private func invariantsPool() -> WordPool {
        poolOf(tenses: [.madi, .mudari], voices: [.malum, .majhul], moods: [.raf, .nasb], forms: [.i, .ii, .x],
               verbTypes: [.salim])
    }

    /// An axis that is live may not vanish from a card.
    @Test("every drawn card carries EVERY live axis, in card order — none is dropped for one word")
    func everyCardCarriesEveryLiveAxis() throws {
        let pool = invariantsPool()
        let liveIds = try liveRows(of: pool).map(\.axis)
        let cards = try cards(60, from: pool)
        #expect(cards.count == 60 && cards.allSatisfy { parseRows(of: $0)?.map(\.axis) == liveIds },
                "every drawn card carries EVERY live axis, in card order — none is dropped for one word")
        #expect(cards.allSatisfy { (parseRows(of: $0) ?? []).allSatisfy { $0.correctKeys.count >= 1 } },
                "and every row on every card has at least one correct answer")
    }

    /// Four right rows and one wrong is a wrong card, and the four survive as parts.
    @Test("a card with one wrong row is a wrong card — the session score counts CARDS")
    func aBuiltCardWithOneWrongRowIsAWrongCard() throws {
        let q = try #require(try cards(60, from: invariantsPool()).first)
        let rows = try #require(parseRows(of: q))
        let oneOff = try #require(rows.first)
        let badKey = try #require(oneOff.options.first { !$0.isCorrect }).key
        let partial = grade(q, .parse(picked: rightPicks(for: rows).merging([oneOff.axis: [badKey]]) { $1 }),
                            answeredAt: answeredAt)
        #expect(partial.isCorrect == false, "a card with one wrong row is a wrong card — the session score counts CARDS")
        #expect(rowJudgements(of: partial)?.filter(\.isCorrect).count == rows.count - 1,
                "and the rows that were right are still recorded right")
        #expect(rowJudgements(of: partial)?.first { $0.axis == oneOff.axis }?.picked == [badKey],
                #"the wrong row remembers what was actually picked — "you said X, it is Y" needs it"#)
    }

    // MARK: Drill shape

    /// N words, one card each. smoke.mjs's drills, written out as pools: past and
    /// present, maʿrūf, marfūʿ, and each drill's verbs and forms.
    @Test(arguments: [
        ("salim", [VerbType.salim, .mudaaf], [VerbForm.i]),
        ("mutall", [VerbType.mithalWaw, .mithalYa, .ajwafWaw, .ajwafYa, .naqisWaw, .naqisYa], [VerbForm.i]),
        ("mazeed", playableTypes, VerbForm.allCases.filter { $0 != .i }),
    ])
    func aDrillIsFiveParseCards(preset: String, verbTypes: [VerbType], forms: [VerbForm]) throws {
        let quiz = try cards(5, from: poolOf(tenses: [.madi, .mudari], voices: [.malum], moods: [.raf],
                                             forms: Set(forms), verbTypes: Set(verbTypes)))
        let shapeOk = quiz.count == 5 && quiz.allSatisfy { q in
            guard case .word(_, let gloss) = q.prompt, let rows = parseRows(of: q) else { return false }
            return !gloss.isEmpty && !q.feedback.readings.isEmpty && !q.wordSpec.rootKey.isEmpty
                && !rows.isEmpty && rows.allSatisfy { !$0.correctKeys.isEmpty }
        }
        #expect(shapeOk, "drill \(preset): exactly 5 parse cards")
        // A question has no tag to say which word of the drill it is.
        #expect(quiz.allSatisfy { !Mirror(reflecting: $0).children.contains { $0.label == "tag" } },
                "drill \(preset): no bundle tag — one word is one card (D-80)")
    }

    /// A mazīd drill on one form deals cards of that form alone.
    @Test("mazeed drill", arguments: VerbForm.allCases.filter { $0 != .i && $0 != .ix })
    func aMazidDrillOnOneFormDealsThatForm(form: VerbForm) throws {
        let pool = poolOf(tenses: [.madi, .mudari], voices: [.malum], moods: [.raf], forms: [form],
                          verbTypes: Set(playableTypes))
        let quiz = try cards(5, from: pool)
        #expect(quiz.count == 5 && quiz.allSatisfy { $0.wordSpec.form == form }, "mazeed drill \(form.rawValue)")
    }
}
