// What an answer option decides and prints: a button only until graded, its particle red only
// once graded, its fill, lift, mark, box, strike and word, its lone Arabic on the right, its 60pt.

import SwiftUI
import Testing
@testable import Awzan

@MainActor
struct AnswerOptionButtonTests {
    // MARK: What it decides

    /// A graded option is drawn without a button, so it takes no taps and keeps its
    /// colours.
    @Test func onlyAnUngradedOptionIsAButton() {
        #expect(AnswerState.allCases.filter(AnswerOptionButton.isButton(in:)) == [.untouched, .picked])
    }

    /// The word follows the English after a dot, and stands alone in an Arabic-only
    /// option.
    @Test func aMissedOptionPrintsItsWordAfterItsEnglishOrAlone() {
        #expect(AnswerOptionButton.verdictText(english: "you (m)", state: .missed) == "· missed")
        #expect(AnswerOptionButton.verdictText(english: nil, state: .missed) == "missed")
        for state in AnswerState.allCases where state != .missed {
            #expect(AnswerOptionButton.verdictText(english: "you (m)", state: state) == nil, "\(state)")
            #expect(AnswerOptionButton.verdictText(english: nil, state: state) == nil, "\(state)")
        }
    }

    /// An Arabic-only option's word stands alone in every state but `missed`, where
    /// the word comes before it.
    @Test func theArabicStandsAloneOnlyWithNothingBeforeIt() {
        for state in AnswerState.allCases {
            #expect(AnswerOptionButton.arabicStandsAlone(english: nil, state: state) == (state != .missed), "\(state)")
            #expect(!AnswerOptionButton.arabicStandsAlone(english: "she", state: state), "\(state)")
        }
    }

    // MARK: The Arabic line

    @Test func theParticleIsPrintedBeforeTheWord() {
        #expect(AnswerOptionButton.arabicLine(word: "يُعَلِّمَا", governingParticle: "لَمْ") == "لَمْ يُعَلِّمَا")
        #expect(AnswerOptionButton.arabicLine(word: "هِيَ", governingParticle: nil) == "هِيَ")
    }

    // MARK: Which clusters turn red

    /// The particle is part of what is asked, so it is ink until the answer is in.
    @Test func nothingIsRedBeforeGrading() {
        for state in AnswerState.allCases where !state.isGraded {
            #expect(AnswerOptionButton.signClusters(governingParticle: "لَمْ", state: state).isEmpty, "\(state)")
        }
    }

    /// لَمْ is two clusters, لَ and مْ: both turn red in every graded option.
    @Test func onceGradedTheParticleIsRedInEveryOption() {
        for state in AnswerState.allCases where state.isGraded {
            #expect(AnswerOptionButton.signClusters(governingParticle: "لَمْ", state: state) == [0, 1], "\(state)")
        }
        #expect(AnswerOptionButton.signClusters(governingParticle: "لَنْ", state: .rest) == [0, 1])
    }

    @Test func anOptionWithNoParticleHasNothingRed() {
        for state in AnswerState.allCases {
            #expect(AnswerOptionButton.signClusters(governingParticle: nil, state: state).isEmpty, "\(state)")
        }
    }

    @Test func aGradedParticleIsDrawnInSign() throws {
        let graded = try RenderedView(option(nil, "يُعَلِّمَا", particle: "لَمْ", .rest))
        let before = try RenderedView(option(nil, "يُعَلِّمَا", particle: "لَمْ", .untouched))
        #expect(graded.contains(Midad.sign))
        #expect(!before.contains(Midad.sign))
    }

    // MARK: What it draws

    @Test func everyOptionIsAtLeastSixtyPointsHigh() throws {
        for state in AnswerState.allCases {
            let drawn = try RenderedView(option("she", "هِيَ", particle: nil, state))
            #expect(drawn.size.height >= Midad.optionHeight, "\(state)")
        }
    }

    /// The box is 22pt and 12pt sit between it and the English.
    @Test func aManyOptionIsWiderByItsTickBoxUntilGraded() throws {
        func width(_ state: AnswerState, _ picking: AnswerPicking) throws -> CGFloat {
            try RenderedView(option("she", "هِيَ", particle: nil, state, picking)).size.width
        }
        let (untouchedMany, untouchedOne) = (try width(.untouched, .many), try width(.untouched, .one))
        let (pickedMany, pickedOne) = (try width(.picked, .many), try width(.picked, .one))
        let (correctMany, correctOne) = (try width(.correct, .many), try width(.correct, .one))
        // Drawn sizes are thirds of a point, so they are compared to within a hair.
        #expect(abs(untouchedMany - untouchedOne - 34) < 0.01)
        #expect(abs(pickedMany - pickedOne - 34) < 0.01)
        #expect(abs(correctMany - correctOne) < 0.01)
    }

    /// A ✓ or ✕ and the 12pt after it widen a graded option, with English or
    /// without; a wrong answer at rest has no mark.
    @Test func aGradedOptionDrawsItsMark() throws {
        func width(_ english: String?, _ state: AnswerState) throws -> CGFloat {
            try RenderedView(option(english, "هِيَ", particle: nil, state)).size.width
        }
        for english in ["she", nil] {
            let plain = try width(english, .untouched)
            #expect(try width(english, .correct) - plain > Midad.space3 + 10, "\(english ?? "Arabic only")")
            #expect(try width(english, .wrong) - plain > Midad.space3 + 10, "\(english ?? "Arabic only")")
            #expect(try abs(width(english, .rest) - plain) < 0.01, "\(english ?? "Arabic only")")
        }
    }

    /// A picked answer on a `many` set ticks its box, a 22pt square of `select` inside
    /// its `selectLine` edge.
    @Test func aPickedManyOptionTicksItsBox() throws {
        func selectArea(_ state: AnswerState, _ picking: AnswerPicking) throws -> CGFloat {
            try RenderedView(option("she", "هِيَ", particle: nil, state, picking)).area(of: Midad.select)
        }
        // Found by difference, as a `many` option is also 34pt wider. The gold inside the
        // 1.5pt edge, less the tick, is a little under 300 square points.
        let tickedBoxArea = try selectArea(.picked, .many) - selectArea(.picked, .one)
        #expect(tickedBoxArea > 200)
        #expect(try abs(selectArea(.untouched, .many) - selectArea(.untouched, .one)) < 10)
    }

    /// The strike is one long line across the English; the letters alone have only
    /// short stretches.
    @Test func aWrongPicksEnglishIsStruckThrough() throws {
        let wrong = try RenderedView(option("command (amr)", "فِعْل أَمْر", particle: nil, .wrong))
        // A right pick's English is the same muted ink, unstruck, and its Arabic is ink.
        let right = try RenderedView(option("command (amr)", "فِعْل أَمْر", particle: nil, .correct))
        #expect(wrong.longestRun(of: Midad.inkMuted) > 40)
        #expect(right.longestRun(of: Midad.inkMuted) < 10)
    }

    /// A picked option is only tinted `selectSoft`, where a picked chip is filled, and
    /// an option at rest keeps its `raised` box, where a chip at rest is clear.
    @Test func anOptionTakesTheOptionsFill() throws {
        let picked = try RenderedView(option("she", "هِيَ", particle: nil, .picked))
        let rest = try RenderedView(option("you (f)", "أَنْتِ", particle: nil, .rest))
        #expect(picked.contains(Midad.selectSoft))
        #expect(rest.contains(Midad.raised))
    }

    /// The `raised` shadow lifts an option off the page until it is graded: the half
    /// point under its bottom edge is shaded, not see-through.
    @Test func anOptionLiftsOffThePageUntilGraded() throws {
        for state in AnswerState.allCases {
            let drawn = try RenderedView(option("she", "هِيَ", particle: nil, state).padding(Midad.space2))
            let underEdge = CGPoint(x: drawn.size.width / 2, y: drawn.size.height - Midad.space2 + 0.5)
            #expect((drawn.pixel(at: underEdge).alpha > 0) == !state.isGraded, "\(state)")
        }
    }

    /// Alone, the Arabic takes the row and sits on the right, 16pt in from the edge.
    @Test func anArabicOnlyOptionsWordSitsOnTheRight() throws {
        let width: CGFloat = 360
        let drawn = try RenderedView(option(nil, "يُعَلِّمَا", particle: nil, .untouched).frame(width: width))
        let word = try #require(drawn.span(of: Midad.ink))
        #expect(word.lowerBound > width / 2)
        #expect(word.upperBound > width - Midad.space4 - 4)
    }

    /// A missed option adds its word before the Arabic: `missed` alone and 12pt where
    /// there is no English, `· missed` and 4pt after the English.
    @Test func aMissedOptionPrintsItsWordWithADotOnlyAfterEnglish() throws {
        func width(_ english: String?, _ state: AnswerState) throws -> CGFloat {
            try RenderedView(option(english, "أَنْتَ", particle: nil, state)).size.width
        }
        func wordWidth(_ word: String) throws -> CGFloat {
            try RenderedView(Text(word.bidiIsolated).typeStyle(.caption)).size.width
        }
        // The `· ` alone is 7pt, so a tolerance of half a point tells them apart.
        let alone = try width(nil, .missed) - width(nil, .correct)
        #expect(abs(alone - (try wordWidth("missed") + Midad.space3)) < 0.5)
        let afterEnglish = try width("you (m)", .missed) - width("you (m)", .correct)
        #expect(abs(afterEnglish - (try wordWidth("· missed") + Midad.space1)) < 0.5)
    }

    @Test func aGradedOptionKeepsItsColoursUndimmed() throws {
        let wrong = try RenderedView(option("command (amr)", "فِعْل أَمْر", particle: nil, .wrong))
        #expect(wrong.contains(Midad.wrongSoft))
        let correct = try RenderedView(option("she", "هِيَ", particle: nil, .correct))
        #expect(correct.contains(Midad.correctSoft))
    }

    private func option(
        _ english: String?, _ arabic: String, particle: String?,
        _ state: AnswerState, _ picking: AnswerPicking = .one
    ) -> some View {
        AnswerOptionButton(english: english, arabic: arabic, governingParticle: particle,
                           state: state, picking: picking) {}
    }
}
