// The answer sheet: the readings line, the tips and their one lightbulb, and the verdict's colour.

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

    /// The diff slot draws the diff it is given, sign and all; without one, nothing is red.
    @Test func theDiffSlotDrawsTheDiff() throws {
        let withDiff = try RenderedView(
            AnswerSheet(
                verdict: .cross, verdictWord: "Not quite", verdictNote: nil,
                readings: [], fullTable: nil,
                diff: AnswerDiff(typed: "يَظْهَرَ", typedLabel: "You wrote", expected: "يَظْهَرُ",
                                 expectedLabel: "Correct", divergeAt: 3, note: nil),
                explanation: "يَظْهَرُ is فِعْل مُضَارِع مَرْفُوع.",
                tips: [], continueButton: AnswerSheetButton("Continue") {}
            )
            .frame(width: 390)
        )
        #expect(withDiff.contains(Midad.signSoft))
    }
}
