// smoke.mjs's grading assertions, ported with their own words: strict typed grading, and a parse card judged row by row.
//
// Each test is named after the smoke.mjs assertion it ports, and its display
// name is that assertion's message.
//
// CHOICE: smoke.mjs asks them of questions its builders drew; these ask them of
// every word the same plan draws from, or of the sample parse card.
// FUTURE FIX, built questions: once the builders are ported, ask these of the
// questions they draw, as smoke.mjs does.

import Foundation
import SarfCore
import Testing
@testable import SarfQuiz

private let answeredAt = Date(timeIntervalSince1970: 1_793_784_600)   // 2026-11-04 09:30 UTC

/// A write-the-word question for every word smoke.mjs's produce plan draws
/// from: every sālim root in Form I, present active marfūʿ, every slot.
///
/// Used by: the typed tests below.
private func theProducePlansQuestions() throws -> [(question: Question, answer: String)] {
    let service = try ConjugationService.load()
    var questions: [(question: Question, answer: String)] = []
    for root in try LexiconService.load().roots where root.verbType == .salim {
        guard let rootForm = root.forms[.i] else { continue }
        let spec = ConjugationSpec(root: root, form: .i, shape: .mudariMalumRaf)
        for slot in Tense.mudari.slots {
            let answer = try #require(service.conjugate(spec, slot: slot), "\(root.key) \(slot)")
            questions.append((Question(
                category: .produce,
                wordSpec: WordSpec(root: root, form: .i, position: .chartCell(shape: .mudariMalumRaf, slot: slot)),
                prompt: .spec(gloss: rootForm.gloss), response: .typed(acceptedWord: answer),
                feedback: Feedback(readings: [], explanation: answer)), answer))
        }
    }
    return questions
}

/// The sample parse card, its rows, and the picks that answer every row right.
///
/// Used by: the parse tests below.
private func theParseCard() throws -> (card: Question, rows: [AxisRow], allRight: [ParseAxis: Set<OptionKey>]) {
    let card = try QuestionSamples.parseCard()
    let rows = try #require(parseRows(of: card))
    return (card, rows, Dictionary(uniqueKeysWithValues: rows.map { ($0.axis, Set($0.correctKeys)) }))
}

/// A card's rows, or nil if it isn't a parse card.
///
/// Used by: theParseCard above.
private func parseRows(of question: Question) -> [AxisRow]? {
    guard case .parse(let rows) = question.response else { return nil }
    return rows
}

/// An answer's row judgements, or nil if it isn't a parse answer.
///
/// Used by: the parse tests below.
private func rowJudgements(of answer: Answer) -> [AxisJudgement]? {
    guard case .parse(let rows) = answer.given else { return nil }
    return rows
}

@Suite("Grading, as smoke.mjs asks it")
struct GradingSmokeTests {
    // MARK: Type 2: the word is the answer, not the prompt

    @Test("strict grading accepts the exact string")
    func strictGradingAcceptsTheExactString() throws {
        let questions = try theProducePlansQuestions()
        #expect(questions.count > 100)
        for (question, answer) in questions {
            #expect(grade(question, .typed(text: answer), answeredAt: answeredAt).isCorrect, "\(answer)")
        }
    }

    @Test("strict grading rejects a dropped final ḥaraka")
    func strictGradingRejectsADroppedFinalHaraka() throws {
        for (question, answer) in try theProducePlansQuestions() {
            let dropped = String(answer.unicodeScalars.dropLast())
            #expect(!grade(question, .typed(text: dropped), answeredAt: answeredAt).isCorrect, "\(answer)")
        }
    }

    /// The third letter, with its marks, becomes X.
    @Test("grading reports where the answer first diverged, by grapheme cluster")
    func gradingReportsWhereTheAnswerFirstDiverged() throws {
        for (question, answer) in try theProducePlansQuestions() {
            var letters = ArabicText.clusters(answer)
            letters[2] = "X"
            let near = grade(question, .typed(text: String(letters)), answeredAt: answeredAt)
            guard case .typed(_, let divergeAt) = near.given else {
                Issue.record("a typed question gives a typed answer"); continue
            }
            #expect(!near.isCorrect && divergeAt == 2, "\(answer)")
        }
    }

    @Test("a correct answer has no divergence index — null, not -1")
    func aCorrectAnswerHasNoDivergenceIndex() throws {
        for (question, answer) in try theProducePlansQuestions() {
            #expect(grade(question, .typed(text: answer), answeredAt: answeredAt).given
                == .typed(text: answer, divergeAt: nil), "\(answer)")
        }
    }

    // MARK: Storage round trip

    @Test("answering every row correctly grades the card correct")
    func answeringEveryRowCorrectlyGradesTheCardCorrect() throws {
        let (card, _, allRight) = try theParseCard()
        #expect(grade(card, .parse(picked: allRight), answeredAt: answeredAt).isCorrect)
    }

    @Test("a parse Answer survives the round trip to storage WITH its per-axis parts")
    func aParseAnswerSurvivesTheRoundTripWithItsParts() throws {
        let (card, rows, allRight) = try theParseCard()
        var picked = allRight
        picked[.doer] = [.pronounSlot(.p3fs)]
        for answer in [grade(card, .parse(picked: allRight), answeredAt: answeredAt),
                       grade(card, .parse(picked: picked), answeredAt: answeredAt)] {
            let revived = try SavedJSON.decode(Answer.self, from: try SavedJSON.encode(answer))
            #expect(revived.isCorrect == answer.isCorrect)
            let parts = try #require(rowJudgements(of: revived))
            #expect(parts.count == rows.count)
            #expect(parts == rowJudgements(of: answer))
        }
    }

    @Test("a parse Answer stores no flat given/expected — the answer is per row, and one flat list would be a second source of truth")
    func aParseAnswerStoresNoFlatGiven() throws {
        let (card, rows, allRight) = try theParseCard()
        let answer = grade(card, .parse(picked: allRight), answeredAt: answeredAt)
        let revived = try SavedJSON.decode(Answer.self, from: try SavedJSON.encode(answer))
        #expect(rowJudgements(of: revived)?.map(\.axis) == rows.map(\.axis))
        #expect(try SavedJSON.encode(answer.given).hasPrefix(#"{"parse":{"rows":["#))
    }

    // MARK: The parse card's load-bearing invariants

    @Test("a card with one wrong row is a wrong card — the session score counts CARDS")
    func aCardWithOneWrongRowIsAWrongCard() throws {
        let (card, rows, allRight) = try theParseCard()
        let partial = grade(card, .parse(picked: try oneRowOff(rows, allRight).picked), answeredAt: answeredAt)
        #expect(partial.isCorrect == false)
    }

    @Test("and the rows that were right are still recorded right")
    func theRowsThatWereRightAreStillRecordedRight() throws {
        let (card, rows, allRight) = try theParseCard()
        let partial = grade(card, .parse(picked: try oneRowOff(rows, allRight).picked), answeredAt: answeredAt)
        #expect(rowJudgements(of: partial)?.filter(\.isCorrect).count == rows.count - 1)
    }

    @Test(#"the wrong row remembers what was actually picked — "you said X, it is Y" needs it"#)
    func theWrongRowRemembersWhatWasPicked() throws {
        let (card, rows, allRight) = try theParseCard()
        let (oneOff, badKey, picked) = try oneRowOff(rows, allRight)
        let partial = grade(card, .parse(picked: picked), answeredAt: answeredAt)
        #expect(rowJudgements(of: partial)?.first { $0.axis == oneOff.axis }?.picked == [badKey])
    }

    /// The first row answered with its first wrong chip, every other row right.
    ///
    /// Used by: the three tests above.
    private func oneRowOff(_ rows: [AxisRow], _ allRight: [ParseAxis: Set<OptionKey>]) throws
        -> (oneOff: AxisRow, badKey: OptionKey, picked: [ParseAxis: Set<OptionKey>]) {
        let oneOff = try #require(rows.first)
        let badKey = try #require(oneOff.options.first { !$0.isCorrect }).key
        return (oneOff, badKey, allRight.merging([oneOff.axis: [badKey]]) { $1 })
    }
}
