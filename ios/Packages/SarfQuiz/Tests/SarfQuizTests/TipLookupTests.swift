// The lookup from an answer to its tips: one row's table per missed row, in card order, a hole showing nothing.

import SarfCore
import Testing
@testable import SarfQuiz

@Suite("Tip lookup")
struct TipLookupTests {
    private let cards: TipCards
    /// يَكْتُبُ's card, the present maʿrūf marfūʿ هُوَ.
    private let yaktubu: Question

    init() throws {
        cards = try TipCards()
        yaktubu = try cards.card("كتب", .i, .mudari, .malum, .raf, .p3ms)
    }

    /// يَكْتُبُ answered past, manṣūb and majhūl: three rows missed.
    private func missedOnThreeRows() throws -> Answer {
        try cards.answer(yaktubu, picking: [
            .tense: [.tense(.madi)], .mood: [.irabState(IrabState(.nasb))], .voice: [.voice(.majhul)],
        ])
    }

    /// A tip named for the row, so the order can be read back.
    private static func tip(for category: JudgementCategory) -> Tip {
        Tip(id: "\(category)", english: "A tip for the \(category) row.", arabicExample: nil)
    }

    /// Each missed row gets its tip, in the card's row order.
    @Test func threeMissedRowsGiveThreeTipsInCardOrder() throws {
        let answer = try missedOnThreeRows()
        let rows = try #require(parseRows(of: yaktubu))
        let missed: [JudgementCategory] = rows.map { JudgementCategory($0.axis) }
            .filter { [.tense, .mood, .voice].contains($0) }
        let tips = Tip.forEachMissedRow(of: answer) { .tip(Self.tip(for: $0.category)) }
        #expect(tips.map(\.category) == missed)
        #expect(tips.map(\.tip) == missed.map(Self.tip(for:)))
    }

    /// A row whose cell is none, or not written, is left out; the others keep their order.
    @Test func aRowWithNoTipOrAHoleIsLeftOut() throws {
        let answer = try missedOnThreeRows()
        let noMood = Tip.forEachMissedRow(of: answer) { $0.category == .mood ? .noTip : .tip(Self.tip(for: $0.category)) }
        #expect(noMood.map(\.category) == [.tense, .voice])
        let holeForVoice = Tip.forEachMissedRow(of: answer) { $0.category == .voice ? nil : .tip(Self.tip(for: $0.category)) }
        #expect(holeForVoice.map(\.category) == [.tense, .mood])
    }

    /// A right answer gets no tip, whatever the tables say.
    @Test func aRightAnswerGetsNoTip() throws {
        let answer = try cards.answer(yaktubu)
        #expect(answer.isCorrect)
        #expect(Tip.forEachMissedRow(of: answer) { .tip(Self.tip(for: $0.category)) }.isEmpty)
        #expect(Tip.forEachMissedRow(of: answer).isEmpty)
    }

    /// A cell split by pronoun gives the tip of the card's own pronoun.
    @Test func aSplitCellReadsTheWordsPronoun() throws {
        let only3ms = TipsByPronoun(p3ms: .voicePrefixDamma, p3md: nil, p3mp: nil, p3fs: nil, p3fd: nil, p3fp: nil,
                                    p2ms: nil, p2md: nil, p2mp: nil, p2fs: nil, p2fd: nil, p2fp: nil, p1s: nil, p1p: nil)
        let confusion = try #require(Confusion.all(in: try missedOnThreeRows()).first { $0.category == .voice })
        #expect(Tip.answering(confusion, in: yaktubu) { _ in .byPronoun(only3ms) } == .voicePrefixDamma)
        let yaktubna = try cards.card("كتب", .i, .mudari, .malum, .raf, .p3fp)
        let theirs = try #require(Confusion.all(in: try cards.answer(yaktubna, picking: [.voice: [.voice(.majhul)]])).first)
        #expect(Tip.answering(theirs, in: yaktubna) { _ in .byPronoun(only3ms) } == nil)
    }

    /// Each category goes to its own table: Tense to TenseTips, Iʿrāb to
    /// IrabTips, Voice to VoiceTips.
    @Test func eachRowGoesToItsOwnTable() throws {
        for confusion in Confusion.all(in: try missedOnThreeRows()) {
            let mistake = TipMistake(confusion, in: yaktubu)
            switch confusion.category {
            case .tense: #expect(Tip.cell(for: mistake) == TenseTips.cell(for: mistake))
            case .mood:  #expect(Tip.cell(for: mistake) == IrabTips.cell(for: mistake))
            case .voice: #expect(Tip.cell(for: mistake) == VoiceTips.cell(for: mistake))
            default:     Issue.record("the card missed a \(confusion.category) row, and this test covers Tense, Iʿrāb and Voice")
            }
        }
        let voice = try #require(Confusion.all(in: try missedOnThreeRows()).first { $0.category == .voice })
        #expect(Tip.answering(voice, in: yaktubu) == .voicePrefixDamma)
    }
}
