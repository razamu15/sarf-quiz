// The answer sheet: the readings line History still reads, the note's semibold names, the tips with their row names and one lightbulb, the verdict's mark and colour, Full table, the diff slot, and its two heights.

import SwiftUI
import Testing
@testable import Awzan

@MainActor
struct AnswerSheetTests {
    /// The tall height, which draws every block, so the drawings below show them all.
    private let tall = AnswerSheetHeight.tall(close: AnswerSheetButton("") {})
    /// The short height, which keeps the handle before the screen is measured.
    private let short = AnswerSheetHeight.short(open: AnswerSheetButton("") {})
    /// The room before the screen is measured: a short sheet keeps its handle, a tall one
    /// shows every block.
    private let unmeasured = AnswerSheetRoom(short: nil, tall: nil)

    // MARK: The readings

    @Test func noReadingsIsNoLine() {
        #expect(AnswerSheet.readingLine([]) == nil)
    }

    @Test func oneReadingIsItself() {
        #expect(AnswerSheet.readingLine(["“she drank”"]) == "“she drank”")
    }

    /// تَنْصُرُ is هِيَ and أَنْتَ, so the sheet reads it both ways, never only one.
    @Test func everyReadingIsShownJoinedByAMiddleDot() {
        #expect(AnswerSheet.readingLine(["“she helps / will help”", "“you (m) help / will help”"])
            == "“she helps / will help” · “you (m) help / will help”")
    }

    // MARK: The note

    /// Each axis name in the note is semibold: the same words draw more ink with the name
    /// set apart than with every word plain.
    @Test func theNoteSetsEachAxisNameInSemibold() throws {
        func drawn(_ parts: [AnswerSheetNotePart]) throws -> RenderedView {
            try RenderedView(
                AnswerSheet.noteText(parts)
                    .typeStyle(.body)
                    .foregroundStyle(Midad.ink)
                    .frame(width: 350, alignment: .leading)
            )
        }
        let named = try drawn([.plain("Four rows right · "), .axisName("Pronoun"), .plain(" missed.")])
        let plain = try drawn([.plain("Four rows right · Pronoun missed.")])
        #expect(named.area(of: Midad.ink) > plain.area(of: Midad.ink) + 5)
    }

    /// A word with nothing to say about it, so what a test reads is the one part it gives.
    private static let noFacts = AnswerSheetFacts(word: "", source: "", line: [], notes: [])

    /// شَرِبَتْ with four facts and one note.
    private static let sharibat = AnswerSheetFacts(
        word: "شَرِبَتْ", source: "from شَرِبَ يَشْرَبُ · Form I",
        line: [AnswerSheetFact(arabic: "مَاضٍ", english: "past"), AnswerSheetFact(arabic: "مَعْرُوف", english: "maʿrūf"),
               AnswerSheetFact(arabic: "هِيَ", english: "she")],
        notes: ["It follows سَمِعَ يَسْمَعُ, kasra / fatḥa."])

    /// A sheet with every text empty, so what a test reads is the one part it gives.
    ///
    /// CHOICE: a test reads one part of a drawing by leaving every other text empty, or by
    /// comparing two drawings that differ only in that part, since a test cannot read what
    /// SwiftUI drew as a tree of views.
    private func bareSheet(_ verdict: VerdictMark, fullTable: AnswerSheetButton? = nil) throws -> RenderedView {
        try RenderedView(
            AnswerSheet(
                verdict: verdict, verdictWord: "", verdictNote: nil, fullTable: fullTable, diff: nil,
                facts: Self.noFacts, tips: [], continueButton: AnswerSheetButton("") {}, height: tall,
                room: unmeasured
            )
            .frame(width: 390)
        )
    }

    // MARK: The tips

    /// How many points of the sheet's details with these tips are `inkMuted`. Every other
    /// text is empty. The details are drawn on their own: in the sheet they sit in a
    /// scroll view, which an offscreen drawing leaves blank.
    /// A tip line with no words, so a test can count what else a tip draws.
    private static let noLine = TipLine(rule: "", arabicExample: nil)

    private func tipPoints(_ tips: [AnswerSheetTip]) throws -> Double {
        try RenderedView(
            AnswerSheetDetails(diff: nil, facts: Self.noFacts, tips: tips)
                .frame(width: 350)
        ).points(of: Midad.inkMuted)
    }

    /// A tip with no text and no row name draws only the lightbulb, and only beside the
    /// first: a second or a third tip adds no lightbulb.
    @Test func theSheetDrawsOneLightbulbHoweverManyTips() throws {
        let blank = AnswerSheetTip(rowName: nil, line: Self.noLine)
        let none = try tipPoints([])
        let one = try tipPoints([blank])
        let three = try tipPoints([blank, blank, blank])
        let lightbulb = one - none
        #expect(lightbulb > 5)
        #expect(three - one < lightbulb / 2)
    }

    /// Every tip is drawn, eight as readily as two: a parse card can miss every row.
    @Test func everyTipIsDrawn() throws {
        func tip(_ rowName: String) -> AnswerSheetTip { AnswerSheetTip(rowName: rowName, line: Self.noLine) }
        let two = try tipPoints([tip("Form"), tip("Tense")])
        let eight = try tipPoints(["Form", "Tense", "Iʿrāb", "Voice", "Pronoun", "Gender", "Person",
                                   "Number"].map(tip))
        #expect(eight > two * 3)
    }

    /// A tip's row name is drawn above it, in semibold: the same name draws more ink set
    /// as a row name than as the start of the tip's own line.
    @Test func aTipsRowNameIsDrawnInSemibold() throws {
        let named = try tipPoints([AnswerSheetTip(rowName: "Pronoun", line: Self.noLine)])
        let plain = try tipPoints([AnswerSheetTip(rowName: nil, line: TipLine(rule: "Pronoun", arabicExample: nil))])
        #expect(named > plain + 5)
    }

    /// The tips draw no rule of their own: the facts' frame is the only one, so a sheet
    /// with a tip has about as much of the rule's colour as one without. A third rule
    /// would add half as much again as the frame's two.
    @Test func theTipsDrawNoRuleAboveThem() throws {
        let facts = AnswerSheetFacts(word: "", source: "", line: [AnswerSheetFact(arabic: nil, english: "")], notes: [])
        func rulePoints(_ tips: [AnswerSheetTip]) throws -> Double {
            try RenderedView(AnswerSheetDetails(diff: nil, facts: facts, tips: tips).frame(width: 350))
                .points(of: Midad.line)
        }
        let withoutTips = try rulePoints([])
        #expect(withoutTips > 500)
        #expect(abs(try rulePoints([AnswerSheetTip(rowName: nil, line: Self.noLine)]) - withoutTips) < withoutTips / 6)
    }

    /// A tip with no row name, on a question with one verdict, draws its line alone.
    @Test func aTipWithNoRowNameDrawsNoName() throws {
        let unnamed = try tipPoints([AnswerSheetTip(rowName: nil, line: Self.noLine)])
        let named = try tipPoints([AnswerSheetTip(rowName: "Voice", line: Self.noLine)])
        #expect(named > unnamed + 5)
    }

    // MARK: The verdict

    private func sheet(_ verdict: VerdictMark, _ word: String) -> some View {
        AnswerSheet(
            verdict: verdict, verdictWord: word, verdictNote: nil,
            fullTable: nil, diff: nil,
            facts: Self.sharibat,
            tips: [], continueButton: AnswerSheetButton("Continue") {}, height: tall, room: unmeasured
        )
        .frame(width: 390)
    }

    /// Only `correct` is checked here: `wrong` is a dark neutral that the blended edge of
    /// ink text can match.
    @Test func aRightAnswersVerdictIsInCorrect() throws {
        let drawn = try RenderedView(sheet(.tick, "Correct"))
        #expect(drawn.contains(Midad.correct))
    }

    /// The ✕ and *Not quite* are `missedVerdict`, so a miss reads as one; a right sheet
    /// draws none of it.
    @Test func aWrongAnswersVerdictIsInMissedVerdict() throws {
        let wrongSheet = try RenderedView(sheet(.cross, "Not quite"))
        let rightSheet = try RenderedView(sheet(.tick, "Correct"))
        #expect(wrongSheet.points(of: Midad.missedVerdict) > 30)
        #expect(!rightSheet.contains(Midad.missedVerdict))
        #expect(!wrongSheet.contains(Midad.correct))
    }

    /// The verdict is a mark as well as a word: with no word at all, the ✓ still draws
    /// `correct`, and the ✕ draws `missedVerdict`.
    @Test func theVerdictDrawsItsMark() throws {
        let tick = try bareSheet(.tick)
        let cross = try bareSheet(.cross)
        #expect(tick.contains(Midad.correct))
        #expect(cross.points(of: Midad.missedVerdict) > 10)
        #expect(!tick.contains(Midad.missedVerdict))
    }

    /// A Full table that is given is drawn: its label and icon add `ink` to the head.
    @Test func aGivenFullTableIsDrawn() throws {
        let withTable = try bareSheet(.tick, fullTable: AnswerSheetButton("Full table") {})
        let withoutTable = try bareSheet(.tick)
        #expect(withTable.points(of: Midad.ink) > withoutTable.points(of: Midad.ink) + 30)
    }

    // MARK: The two heights

    /// A tall sheet draws every block; a short one draws them all only once they are
    /// measured to fit its short room, and until then keeps its handle.
    @Test func whenTheSheetDrawsEveryBlock() {
        #expect(AnswerSheet.drawsEveryBlock(at: tall, shortRoom: nil, everyBlockHeight: 900))
        #expect(AnswerSheet.drawsEveryBlock(at: short, shortRoom: 240, everyBlockHeight: 190))
        #expect(AnswerSheet.drawsEveryBlock(at: short, shortRoom: 240, everyBlockHeight: 240))
        #expect(!AnswerSheet.drawsEveryBlock(at: short, shortRoom: 240, everyBlockHeight: 410))
        #expect(!AnswerSheet.drawsEveryBlock(at: short, shortRoom: nil, everyBlockHeight: 190))
        #expect(!AnswerSheet.drawsEveryBlock(at: short, shortRoom: 240, everyBlockHeight: nil))
    }

    /// The See why tab is drawn only on a short sheet with more to show.
    @Test func whenTheSheetDrawsTheSeeWhyTab() {
        #expect(AnswerSheet.drawsSeeWhyTab(at: short, drawsEveryBlock: false))
        #expect(!AnswerSheet.drawsSeeWhyTab(at: short, drawsEveryBlock: true))
        #expect(!AnswerSheet.drawsSeeWhyTab(at: tall, drawsEveryBlock: true))
    }

    /// The tab shows whole at rest and is gone a quarter of the way open; a short sheet
    /// pulled down keeps it whole.
    @Test func theSeeWhyTabFadesByAQuarterOpen() {
        #expect(AnswerSheet.seeWhyTabOpacity(openness: 0) == 1)
        #expect(AnswerSheet.seeWhyTabOpacity(openness: -0.2) == 1)
        #expect(AnswerSheet.seeWhyTabOpacity(openness: 0.125) == 0.5)
        #expect(AnswerSheet.seeWhyTabOpacity(openness: 0.25) == 0)
        #expect(AnswerSheet.seeWhyTabOpacity(openness: 1) == 0)
    }

    /// A short sheet after a miss draws the tab's gold on its top edge, and stands no
    /// taller for it; a tall sheet, or a short one with no tab, draws no gold.
    @Test func theSeeWhyTabIsDrawnOnlyOnAShortSheetAndChangesNoHeight() throws {
        func drawn(_ height: AnswerSheetHeight, seeWhy: String?) throws -> RenderedView {
            try RenderedView(
                AnswerSheet(
                    verdict: .cross, verdictWord: "Not quite", verdictNote: nil, seeWhy: seeWhy, fullTable: nil,
                    diff: nil, facts: Self.sharibat, tips: [], continueButton: AnswerSheetButton("") {},
                    height: height, room: unmeasured
                )
                .frame(width: 390)
                .padding(.top, 40)
            )
        }
        let withTab = try drawn(short, seeWhy: "See why")
        let withoutTab = try drawn(short, seeWhy: nil)
        #expect(withTab.contains(Midad.selectLine))
        #expect(!withoutTab.contains(Midad.selectLine))
        #expect(withTab.size == withoutTab.size)
        #expect(!(try drawn(tall, seeWhy: "See why")).contains(Midad.selectLine))
    }

    /// A sheet at this height, with these facts.
    private func drawnSheet(_ height: AnswerSheetHeight, facts: AnswerSheetFacts) throws -> RenderedView {
        try RenderedView(
            AnswerSheet(
                verdict: .cross, verdictWord: "Not quite", verdictNote: nil, fullTable: nil,
                diff: nil, facts: facts, tips: [], continueButton: AnswerSheetButton("") {},
                height: height, room: unmeasured
            )
            .frame(width: 390)
        )
    }

    /// A short sheet is the verdict and Continue: its facts wait for the tall one, so two
    /// short sheets that differ only in those draw the same.
    @Test func aShortSheetLeavesTheFactsToTheTallOne() throws {
        let one = try drawnSheet(short, facts: Self.sharibat)
        let other = try drawnSheet(short, facts: Self.noFacts)
        #expect(try one.difference(from: other).area == 0)
    }

    /// A short sheet is shorter than a tall one by the details it keeps out of sight.
    @Test func aShortSheetIsShorterThanATallOne() throws {
        let shortSheet = try drawnSheet(short, facts: Self.sharibat)
        let tallSheet = try drawnSheet(tall, facts: Self.sharibat)
        #expect(tallSheet.size.height > shortSheet.size.height + 40)
    }

    /// The handle is drawn on a short sheet with more to show, and on a tall one: the
    /// only `lineStrong` in a sheet with no Full table is its bar.
    @Test func aShortSheetAndATallOneDrawTheirHandle() throws {
        #expect(try drawnSheet(short, facts: Self.noFacts).contains(Midad.lineStrong))
        #expect(try drawnSheet(tall, facts: Self.noFacts).contains(Midad.lineStrong))
    }

    /// With less tall room than it needs, a tall sheet stands as tall as its room, keeps
    /// Continue at its foot and scrolls the facts above it. Continue's empty action
    /// fill sits 20pt up from the bottom of a 260pt room whose facts alone run past
    /// 260pt.
    @Test func aTallSheetShortOfRoomKeepsContinueAtItsFoot() throws {
        let notes = Array(repeating: "It follows نَصَرَ يَنْصُرُ, fatḥa / ḍamma. One written form, several readings: doer.",
                          count: 8)
        let drawn = try RenderedView(
            AnswerSheet(
                verdict: .tick, verdictWord: "Correct", verdictNote: nil, fullTable: nil, diff: nil,
                facts: AnswerSheetFacts(word: "تَنْصُرُ", source: "from نَصَرَ يَنْصُرُ · Form I", line: [], notes: notes),
                tips: [], continueButton: AnswerSheetButton("") {}, height: tall,
                room: AnswerSheetRoom(short: nil, tall: 260)
            )
            .frame(width: 390)
        )
        #expect(abs(drawn.size.height - 260) < 0.5)
        // The button is 52pt tall, its foot 20pt from the sheet's.
        #expect(drawn.share(of: Midad.action, in: CGRect(x: 60, y: 200, width: 270, height: 28)) > 0.9)
    }

    /// The diff slot draws the diff it is given: its marked letters and the tint behind them.
    @Test func theDiffSlotDrawsTheDiff() throws {
        let withDiff = try RenderedView(
            AnswerSheetDetails(
                diff: AnswerDiff(typed: "يَظْهَرَ", typedLabel: "You wrote", expected: "يَظْهَرُ",
                                 expectedLabel: "Correct", marking: [3], note: nil),
                facts: Self.sharibat, tips: []
            )
            .frame(width: 350)
        )
        #expect(withDiff.contains(Midad.sign))
        #expect(withDiff.share(of: Midad.signSoft) > 0.003)
    }

    // MARK: The facts

    /// The details drawn on their own at this width.
    private func detailsHeight(_ facts: AnswerSheetFacts, width: CGFloat = 350) throws -> CGFloat {
        try RenderedView(AnswerSheetDetails(diff: nil, facts: facts, tips: []).frame(width: width)).size.height
    }

    /// The fact line wraps to a second line when its facts don't fit, and does not shrink them.
    @Test func theFactLineWrapsWhenItIsFull() throws {
        func facts(_ count: Int) -> AnswerSheetFacts {
            AnswerSheetFacts(word: "تَنْصُرُ", source: "from نَصَرَ يَنْصُرُ · Form I",
                             line: Array(repeating: AnswerSheetFact(arabic: "مُضَارِع", english: "present"), count: count),
                             notes: [])
        }
        let oneLine = try detailsHeight(facts(3))
        let wrapped = try detailsHeight(facts(8))
        #expect(wrapped > oneLine + 40)
    }

    /// A fact with no Arabic, or no English, still draws.
    @Test func aFactWithOneHalfDraws() throws {
        let cell = { (fact: AnswerSheetFact) in
            try RenderedView(AnswerSheetFactCell(fact: fact).frame(width: 100)).size.height
        }
        let both = try cell(AnswerSheetFact(arabic: "مَرْفُوع", english: "marfūʿ"))
        let arabicOnly = try cell(AnswerSheetFact(arabic: "مَرْفُوع", english: nil))
        let englishOnly = try cell(AnswerSheetFact(arabic: nil, english: "to help"))
        #expect(arabicOnly > 0 && englishOnly > 0)
        #expect(both > arabicOnly && both > englishOnly)
    }

    /// The notes and the headline add to the details.
    @Test func theNotesAreDrawnUnderTheLine() throws {
        let withNote = try detailsHeight(Self.sharibat)
        let without = try detailsHeight(AnswerSheetFacts(word: Self.sharibat.word, source: Self.sharibat.source,
                                                         line: Self.sharibat.line, notes: []))
        #expect(withNote > without + 10)
    }
}
