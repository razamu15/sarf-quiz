// The answer sheet: the readings line, the note's semibold names, the tips and their one lightbulb, the verdict's mark and colour, Full table, the diff slot.

import SwiftUI
import Testing
@testable import Awzan

@MainActor
struct AnswerSheetTests {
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
        let named = try drawn([.plain("Four rows right · "), .axisName("Who the doer can be"), .plain(" missed.")])
        let plain = try drawn([.plain("Four rows right · Who the doer can be missed.")])
        #expect(named.area(of: Midad.ink) > plain.area(of: Midad.ink) + 5)
    }

    // MARK: The tips

    @Test func noTipsDrawNothing() {
        #expect(AnswerSheet.drawnTips([]) == [])
    }

    @Test func oneTipHasTheLightbulb() {
        #expect(AnswerSheet.drawnTips(["The تـ prefix serves both هِيَ and أَنْتَ."])
            == [AnswerSheetTip(text: "The تـ prefix serves both هِيَ and أَنْتَ.", hasLightbulb: true)])
    }

    /// Two tips read as one note: the lightbulb is on the first only.
    @Test func ofTwoTipsOnlyTheFirstHasTheLightbulb() {
        #expect(AnswerSheet.drawnTips(["first", "second"]).map(\.hasLightbulb) == [true, false])
        #expect(AnswerSheet.drawnTips(["first", "second"]).map(\.text) == ["first", "second"])
    }

    /// A sheet with every text empty, so what a test reads is the one part it gives.
    ///
    /// CHOICE: a test reads one part of a drawing by leaving every other text empty, or by
    /// comparing two drawings that differ only in that part, since a test cannot read what
    /// SwiftUI drew as a tree of views.
    private func bareSheet(_ verdict: VerdictMark, fullTable: AnswerSheetButton? = nil) throws -> RenderedView {
        try RenderedView(
            AnswerSheet(
                verdict: verdict, verdictWord: "", verdictNote: nil, readings: [], fullTable: fullTable, diff: nil,
                explanation: "", tips: [], continueButton: AnswerSheetButton("") {}
            )
            .frame(width: 390)
        )
    }

    /// How many points of the sheet's details with these tips are `inkMuted`. Every text
    /// is empty, so what `inkMuted` the tips add is a lightbulb. The details are drawn on
    /// their own: in the sheet they sit in a scroll view, which an offscreen drawing
    /// leaves blank.
    private func lightbulbPoints(tips: [String]) throws -> Double {
        try RenderedView(
            AnswerSheetDetails(diff: nil, explanation: "", tips: AnswerSheet.drawnTips(tips))
                .frame(width: 350)
        ).points(of: Midad.inkMuted)
    }

    /// The details draw the lightbulb only where the tip has it: a second tip adds no
    /// second lightbulb.
    @Test func theSheetDrawsOneLightbulbForTwoTips() throws {
        let none = try lightbulbPoints(tips: [])
        let one = try lightbulbPoints(tips: [""])
        let two = try lightbulbPoints(tips: ["", ""])
        let lightbulb = one - none
        #expect(lightbulb > 5)
        #expect(two - one < lightbulb / 2)
    }

    // MARK: The verdict

    private func sheet(_ verdict: VerdictMark, _ word: String) -> some View {
        AnswerSheet(
            verdict: verdict, verdictWord: word, verdictNote: nil,
            readings: ["“she drank”"], fullTable: nil, diff: nil,
            explanation: "شَرِبَتْ is فِعْل مَاضٍ, Form I, from شَرِبَ يَشْرَبُ.",
            tips: [], continueButton: AnswerSheetButton("Continue") {}
        )
        .frame(width: 390)
    }

    /// Only `correct` is checked here: `wrong` is a dark neutral that the blended edge of
    /// ink text can match.
    @Test func aRightAnswersVerdictIsInCorrect() throws {
        let drawn = try RenderedView(sheet(.tick, "Correct"))
        #expect(drawn.contains(Midad.correct))
    }

    /// The ✕ and *Not quite* are `wrong`, so the wrong sheet holds more of it than the
    /// right one, whose only `wrong`-like pixels are the blended edges of its ink.
    @Test func aWrongAnswersVerdictIsInWrongAndNeverRed() throws {
        let wrongSheet = try RenderedView(sheet(.cross, "Not quite"))
        let rightSheet = try RenderedView(sheet(.tick, "Correct"))
        #expect(wrongSheet.share(of: Midad.wrong) > rightSheet.share(of: Midad.wrong) + 0.002)
        #expect(!wrongSheet.contains(Midad.correct))
        #expect(!wrongSheet.contains(Midad.sign))
    }

    /// The verdict is a mark as well as a word: with no word at all, the ✓ still draws
    /// `correct`, and the ✕ adds `wrong` that the ✓'s sheet doesn't have.
    @Test func theVerdictDrawsItsMark() throws {
        let tick = try bareSheet(.tick)
        let cross = try bareSheet(.cross)
        #expect(tick.contains(Midad.correct))
        #expect(cross.points(of: Midad.wrong) > tick.points(of: Midad.wrong) + 10)
    }

    /// A Full table that is given is drawn: its label and icon add `ink` to the head.
    @Test func aGivenFullTableIsDrawn() throws {
        let withTable = try bareSheet(.tick, fullTable: AnswerSheetButton("Full table") {})
        let withoutTable = try bareSheet(.tick)
        #expect(withTable.points(of: Midad.ink) > withoutTable.points(of: Midad.ink) + 30)
    }

    // MARK: Short of room

    /// Given less height than it needs, the sheet keeps Continue at its foot and
    /// scrolls the explanation above it. Continue's empty ink fill sits 20pt up from the
    /// bottom of a 260pt sheet whose explanation alone runs past 260pt.
    @Test func aSheetShortOfRoomKeepsContinueAtItsFoot() throws {
        let explanation = String(repeating: "تَنْصُرُ is فِعْل مُضَارِع, Form I, from نَصَرَ يَنْصُرُ. ", count: 8)
        let drawn = try RenderedView(
            AnswerSheet(
                verdict: .tick, verdictWord: "Correct", verdictNote: nil, readings: [], fullTable: nil, diff: nil,
                explanation: explanation, tips: [], continueButton: AnswerSheetButton("") {}
            )
            .frame(width: 390, height: 260)
        )
        // The button is 52pt tall, its foot 20pt from the sheet's.
        #expect(drawn.share(of: Midad.ink, in: CGRect(x: 60, y: 200, width: 270, height: 28)) > 0.9)
    }

    /// The diff slot draws the diff it is given: its marked letters and the tint behind them.
    @Test func theDiffSlotDrawsTheDiff() throws {
        let withDiff = try RenderedView(
            AnswerSheetDetails(
                diff: AnswerDiff(typed: "يَظْهَرَ", typedLabel: "You wrote", expected: "يَظْهَرُ",
                                 expectedLabel: "Correct", divergeAt: 3, note: nil),
                explanation: "يَظْهَرُ is فِعْل مُضَارِع مَرْفُوع.", tips: []
            )
            .frame(width: 350)
        )
        #expect(withDiff.contains(Midad.sign))
        #expect(withDiff.share(of: Midad.signSoft) > 0.003)
    }
}
