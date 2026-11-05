// What an answer option prints: its particle beside the word, red only once graded, its mark,
// its ticked box, its strike, and its 60pt minimum height.

import SwiftUI
import Testing
@testable import Awzan

@MainActor
struct AnswerOptionButtonTests {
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

    /// A picked answer on a `many` set ticks its box, a 22pt square of `select`.
    @Test func aPickedManyOptionTicksItsBox() throws {
        func selectArea(_ state: AnswerState, _ picking: AnswerPicking) throws -> CGFloat {
            try RenderedView(option("she", "هِيَ", particle: nil, state, picking)).area(of: Midad.select)
        }
        // Paper's `select` is the ink of the Arabic, so the box is found by difference.
        // A `many` option is also 34pt wider, and its 1pt `select` border adds a strip.
        #expect(try selectArea(.picked, .many) - selectArea(.picked, .one) > 300)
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
