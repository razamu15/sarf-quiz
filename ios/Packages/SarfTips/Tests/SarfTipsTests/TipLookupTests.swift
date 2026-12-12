// The lookup from an answer to its tips: one for each missed row that has one, in card order.

import SarfCore
import Testing
@testable import SarfQuiz
@testable import SarfTips

@Suite("Tip lookup")
struct TipLookupTests {
    private let cards: TipCards

    init() throws {
        cards = try TipCards()
    }

    /// يَكْتُبُ answered past, manṣūb and majhūl: a tip for each, in the card's row order.
    @Test func eachMissedRowGivesItsTipInCardOrder() throws {
        let yaktubu = try cards.card("كتب", .i, .mudari, .malum, .raf, .p3ms)
        let answer = try cards.answer(yaktubu, picking: [
            .tense: [.tense(.madi)], .mood: [.irabState(.nasb)], .voice: [.voice(.majhul)],
        ])
        let rows = try #require(parseRows(of: yaktubu))
        let tips = Tip.forEachMissedRow(of: answer)
        #expect(tips.map(\.category) == rows.map { JudgementCategory($0.axis) }.filter { [.tense, .mood, .voice].contains($0) })
        #expect(tips.first { $0.category == .tense }?.tip == .named("tense-prefix-in-front"))
        #expect(tips.first { $0.category == .voice }?.tip == .named("voice-prefix-damma"))
        for confusion in Confusion.all(in: answer) {
            #expect(Tip.answering(confusion, in: yaktubu) == tips.first { $0.category == confusion.category }?.tip)
        }
    }

    /// A command's Voice row has no tip written, so it is left out and the other rows keep theirs.
    @Test func aRowWithNoTipIsLeftOut() throws {
        let commandCards = try DoerTipCards(tenses: [.madi, .amr])
        let uktub = try commandCards.card("كتب", .i, .amr, nil, .p2ms)
        let majhulPicked = Confusion.keys(category: .voice, picked: [.voice(.majhul)], wanted: [.voice(.malum)])
        #expect(TipBook.bundled.cell(for: TipMistake(majhulPicked, in: uktub)) == .noTip(.notWritten))
        #expect(Tip.answering(majhulPicked, in: uktub) == nil)
    }

    @Test func aRightAnswerGetsNoTip() throws {
        let answer = try cards.answer(try cards.card("كتب", .i, .mudari, .malum, .raf, .p3ms))
        #expect(answer.isCorrect)
        #expect(Tip.forEachMissedRow(of: answer).isEmpty)
    }

    /// A split the word has no value for gives no tip: a lafīf verb is neither nāqiṣ nor ordinary.
    @Test func aSplitTheWordHasNoValueForGivesNoTip() throws {
        let cell = TipCell.split(by: .naqis, boxes: ["ordinary": .tip(id: "doer-madi-huwa"), "naqis": .tip(id: "doer-madi-huwa")])
        let waliya = try #require(try LexiconService.load().root(forKey: "ولي"))
        let word = WordSpec(root: waliya, form: .i, position: .chartCell(shape: .madiMalum, slot: .p3ms))
        #expect(word.verbType == .lafifMafruq)
        #expect(cell.box(for: word) == nil)
        #expect(TipBook.bundled.tip(in: cell, for: word) == nil)
    }

    /// The welcome screen's tip is the one a real card of يَكْتُبُونَ gets for the same pick.
    @Test func theWelcomeExamplesTipIsTheOneTheIrabRowGives() throws {
        let example = IntroductionExample.yaktubuna
        let root = try #require(try LexiconService.load().root(forKey: example.rootKey))
        let card = try cards.card(example.rootKey, example.form, .mudari, .malum, .raf, example.slot)
        let answer = try cards.answer(card, picking: [.mood: [.irabState(example.irabStatePicked)]])
        #expect(example.irabTip(root: root) == .named("irab-nun-kept-or-dropped"))
        #expect(Tip.forEachMissedRow(of: answer).map(\.tip) == [.named("irab-nun-kept-or-dropped")])
    }
}
