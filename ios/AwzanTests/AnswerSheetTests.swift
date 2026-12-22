// The answer sheet: the readings line History still reads, the note's semibold names, the tips with their row names and one lightbulb, the verdict's mark and colour, Full table, the diff slot, its two heights and its pull bar.

import SwiftUI
import Testing
@testable import Awzan

@MainActor
struct AnswerSheetTests {
    /// The tall height, which draws every block, so the drawings below show them all.
    private let tall = AnswerSheetHeight.tall(close: AnswerSheetButton("") {})
    /// The short height, which keeps the pull bar before the screen is measured.
    private let short = AnswerSheetHeight.short(open: AnswerSheetButton("") {})
    /// The room before the screen is measured: a short sheet keeps its pull bar, a tall one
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

    // MARK: The wrong rows

    /// The wrong rows are drawn under the facts, one pill each: the details grow by a
    /// line of pills, and two rows draw wider than one.
    @Test func theWrongRowsAreDrawnAsPillsUnderTheFacts() throws {
        func details(_ incorrectRows: [String]?) throws -> RenderedView {
            try RenderedView(
                AnswerSheetDetails(diff: nil, incorrectRows: incorrectRows, facts: Self.sharibat, tips: [])
                    .frame(width: 350))
        }
        let pillHeight = try RenderedView(Pill("Voice", mark: .cross)).size.height
        #expect(try details(["Voice"]).size.height >= (try details(nil)).size.height + pillHeight)
        let one = try RenderedView(AnswerSheetWrongRows(rowNames: ["Voice"]))
        let two = try RenderedView(AnswerSheetWrongRows(rowNames: ["Voice", "Pronoun"]))
        #expect(two.size.width > one.size.width + 40)
        #expect(two.size.height == one.size.height)
    }

    /// A word with nothing to say about it, so what a test reads is the one part it gives.
    private static let noFacts = AnswerSheetFacts(word: "", pronounParts: [], source: .sample(), grid: [], notes: [])

    /// شَرِبَتْ with its pronoun's parts, its root and verb, two facts and one note.
    private static let sharibat = AnswerSheetFacts(
        word: "شَرِبَتْ",
        pronounParts: [AnswerSheetPronounParts(gender: "feminine", number: "singular", person: "3rd person")],
        source: .sample(root: ["ش", "ر", "ب"], verb: "شَرِبَ يَشْرَبُ", note: "Form I · bāb سَمِعَ يَسْمَعُ"),
        grid: [AnswerSheetFact(label: "Tense", arabic: "مَاضٍ", english: "past"),
               AnswerSheetFact(label: "Voice", arabic: "مَعْرُوف", english: "maʿrūf")],
        notes: ["Its verb is شَرِبَ يَشْرَبُ."])

    /// A sheet with every text empty, so what a test reads is the one part it gives.
    ///
    /// CHOICE: a test reads one part of a drawing by leaving every other text empty, or by
    /// comparing two drawings that differ only in that part, since a test cannot read what
    /// SwiftUI drew as a tree of views.
    private func bareSheet(_ verdict: VerdictMark, fullTable: AnswerSheetButton? = nil) throws -> RenderedView {
        try RenderedView(
            AnswerSheet(
                verdict: verdict, verdictWord: "", verdictNote: nil, incorrectRows: nil, fullTable: fullTable, diff: nil,
                facts: Self.noFacts, tips: [], foot: AnswerSheetFoot(side: nil, main: AnswerSheetButton("") {}), height: tall,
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
            AnswerSheetDetails(diff: nil, incorrectRows: nil, facts: Self.noFacts, tips: tips)
                .frame(width: 350)
        ).points(of: Midad.inkMuted)
    }

    /// A tip with no text and no row name draws only the lightbulb, and every tip has
    /// its own: three tips draw three lightbulbs.
    @Test func theSheetDrawsALightbulbBesideEveryTip() throws {
        let blank = AnswerSheetTip(rowName: nil, line: Self.noLine)
        let none = try tipPoints([])
        let one = try tipPoints([blank])
        let three = try tipPoints([blank, blank, blank])
        let lightbulb = one - none
        #expect(lightbulb > 5)
        #expect(abs((three - none) - 3 * lightbulb) < lightbulb / 2)
    }

    /// Every tip is drawn, eight as readily as two: a parse card can miss every row.
    @Test func everyTipIsDrawn() throws {
        func tip(_ rowName: String) -> AnswerSheetTip { AnswerSheetTip(rowName: rowName, line: Self.noLine) }
        let two = try tipPoints([tip("Form"), tip("Tense")])
        let eight = try tipPoints(["Form", "Tense", "Iʿrāb", "Voice", "Pronoun", "Gender", "Person",
                                   "Number"].map(tip))
        #expect(eight > two * 3)
    }

    /// An end button is drawn after the tips, as a `lineStrong` outline the width of the details.
    @Test func anEndButtonIsDrawnAfterTheTips() throws {
        let tips = [AnswerSheetTip(rowName: "Pronoun", line: TipLine(rule: "The ending is أَنْتِ.", arabicExample: nil))]
        let drawn = try RenderedView(
            AnswerSheetDetails(diff: nil, incorrectRows: nil, facts: Self.noFacts, tips: tips,
                               endButton: IconAction("Report a problem", systemImage: "exclamationmark.bubble") {})
                .frame(width: 350))
        let outline = try #require(drawn.bounds(of: Midad.lineStrong, tolerance: 2))
        // The small button's 36pt, at the very foot of the details.
        #expect(abs(outline.height - 36) < 1.5, "\(outline)")
        #expect(abs(outline.maxY - drawn.size.height) < 1.5, "\(outline) \(drawn.size)")
        #expect(outline.width > 340, "\(outline)")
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
        let facts = AnswerSheetFacts(word: "", pronounParts: [], source: .sample(), grid: [AnswerSheetFact(label: nil, arabic: nil, english: "")],
                                     notes: [])
        func rulePoints(_ tips: [AnswerSheetTip]) throws -> Double {
            try RenderedView(AnswerSheetDetails(diff: nil, incorrectRows: nil, facts: facts, tips: tips).frame(width: 350))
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
            verdict: verdict, verdictWord: word, verdictNote: nil, incorrectRows: nil,
            fullTable: nil, diff: nil,
            facts: Self.sharibat,
            tips: [], foot: AnswerSheetFoot(side: nil, main: AnswerSheetButton("Continue") {}), height: tall, room: unmeasured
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
    /// measured to fit its short room, and until then keeps its pull bar.
    @Test func whenTheSheetDrawsEveryBlock() {
        #expect(AnswerSheet.drawsEveryBlock(at: tall, shortRoom: nil, everyBlockHeight: 900))
        #expect(AnswerSheet.drawsEveryBlock(at: short, shortRoom: 240, everyBlockHeight: 190))
        #expect(AnswerSheet.drawsEveryBlock(at: short, shortRoom: 240, everyBlockHeight: 240))
        #expect(!AnswerSheet.drawsEveryBlock(at: short, shortRoom: 240, everyBlockHeight: 410))
        #expect(!AnswerSheet.drawsEveryBlock(at: short, shortRoom: nil, everyBlockHeight: 190))
        #expect(!AnswerSheet.drawsEveryBlock(at: short, shortRoom: 240, everyBlockHeight: nil))
    }

    /// A short sheet's pull bar says what opening shows, and its words are gone half way
    /// open; a short sheet pulled down keeps them whole.
    @Test func thePullBarsWordsFadeByHalfOpen() {
        #expect(SheetPullBar.wordsOpacity(openness: 0) == 1)
        #expect(SheetPullBar.wordsOpacity(openness: -0.2) == 1)
        #expect(SheetPullBar.wordsOpacity(openness: 0.25) == 0.5)
        #expect(SheetPullBar.wordsOpacity(openness: 0.5) == 0)
        #expect(SheetPullBar.wordsOpacity(openness: 1) == 0)
    }

    /// A short sheet draws its pull bar's words, and a tall one only its down chevron: the
    /// short sheet's `selectLine` is more by the words.
    @Test func aShortSheetsPullBarSaysWhatOpeningShows() throws {
        func drawn(_ height: AnswerSheetHeight) throws -> RenderedView {
            try RenderedView(
                AnswerSheet(
                    verdict: .tick, verdictWord: "", verdictNote: nil, incorrectRows: nil, fullTable: nil,
                    diff: nil, facts: Self.noFacts, tips: [], foot: AnswerSheetFoot(side: nil, main: AnswerSheetButton("") {}),
                    height: height, room: unmeasured
                )
                .frame(width: 390)
            )
        }
        let shortSheet = try drawn(.short(open: AnswerSheetButton("See the word") {}))
        let tallSheet = try drawn(tall)
        #expect(shortSheet.contains(Midad.selectSoft))
        #expect(tallSheet.contains(Midad.selectSoft))
        #expect(shortSheet.points(of: Midad.selectLine) > tallSheet.points(of: Midad.selectLine) + 30)
    }

    /// A sheet at this height, with these facts.
    private func drawnSheet(_ height: AnswerSheetHeight, facts: AnswerSheetFacts) throws -> RenderedView {
        try RenderedView(
            AnswerSheet(
                verdict: .cross, verdictWord: "Not quite", verdictNote: nil, incorrectRows: nil, fullTable: nil,
                diff: nil, facts: facts, tips: [], foot: AnswerSheetFoot(side: nil, main: AnswerSheetButton("") {}),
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

    /// The pull bar is drawn on a short sheet with more to show, and on a tall one: the
    /// only `lineStrong` in a sheet with no Full table is its handle.
    @Test func aShortSheetAndATallOneDrawTheirPullBar() throws {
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
                verdict: .tick, verdictWord: "Correct", verdictNote: nil, incorrectRows: nil, fullTable: nil, diff: nil,
                facts: AnswerSheetFacts(word: "تَنْصُرُ", pronounParts: [], source: .sample(verb: "نَصَرَ يَنْصُرُ", note: "Form I"),
                                        grid: [], notes: notes),
                tips: [], foot: AnswerSheetFoot(side: nil, main: AnswerSheetButton("") {}), height: tall,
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
                incorrectRows: nil, facts: Self.sharibat, tips: []
            )
            .frame(width: 350)
        )
        #expect(withDiff.contains(Midad.sign))
        #expect(withDiff.share(of: Midad.signSoft) > 0.003)
    }
}
