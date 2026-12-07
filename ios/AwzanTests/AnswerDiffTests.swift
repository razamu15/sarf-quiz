// The typed-answer diff: which clusters are marked on each line, the tint behind them, and each line's label in its mark's colour.

import SwiftUI
import Testing
@testable import Awzan

@MainActor
struct AnswerDiffTests {
    /// يَظْهَرَ against يَظْهَرُ: both lines mark their fourth cluster, the رَ and the رُ,
    /// each with its ḥaraka.
    @Test func bothLinesMarkTheSameClusterWithItsMarks() {
        #expect(SignText.runs(of: "يَظْهَرَ", marking: [3]) == [
            SignRun(text: "يَظْهَ", isSign: false), SignRun(text: "رَ", isSign: true),
        ])
        #expect(SignText.runs(of: "يَظْهَرُ", marking: [3]) == [
            SignRun(text: "يَظْهَ", isSign: false), SignRun(text: "رُ", isSign: true),
        ])
    }

    /// يُنْصِرُ against يَنْصُرَ: three letters apart from each other are each marked, and
    /// the right letter between them is left plain.
    @Test func everyDifferingClusterIsMarkedOnBothLines() {
        #expect(SignText.runs(of: "يُنْصِرُ", marking: [0, 2, 3]) == [
            SignRun(text: "يُ", isSign: true), SignRun(text: "نْ", isSign: false), SignRun(text: "صِرُ", isSign: true),
        ])
        #expect(SignText.runs(of: "يَنْصُرَ", marking: [0, 2, 3]) == [
            SignRun(text: "يَ", isSign: true), SignRun(text: "نْ", isSign: false), SignRun(text: "صُرَ", isSign: true),
        ])
    }

    /// نَصَرَ against نَصَرَتْ: the typed word has no fourth cluster, so only تْ is marked.
    @Test func aShorterTypedWordIsLeftPlain() {
        #expect(SignText.runs(of: "نَصَرَ", marking: [3]) == [SignRun(text: "نَصَرَ", isSign: false)])
        #expect(SignText.runs(of: "نَصَرَتْ", marking: [3]) == [
            SignRun(text: "نَصَرَ", isSign: false), SignRun(text: "تْ", isSign: true),
        ])
    }

    // MARK: What the diff draws

    /// يَظْهَرَ over يَظْهَرُ, marked at رَ and رُ.
    private func oneHarakaOff(note: String?) throws -> RenderedView {
        try RenderedView(
            AnswerDiff(typed: "يَظْهَرَ", typedLabel: "You wrote", expected: "يَظْهَرُ", expectedLabel: "Correct",
                       marking: [3], note: note)
                .frame(width: 360).background(Midad.raised)
        )
    }

    /// The marked letters are `sign`.
    @Test func aMissMarksItsClusterInSign() throws {
        #expect(try oneHarakaOff(note: "It diverges at letter 4.").contains(Midad.sign))
    }

    /// The tint behind رَ and رُ is a fair share of the diff. The blended edge of a `sign`
    /// letter on `ground` can match `signSoft` too, but only a point here and there.
    @Test func aMissPutsItsClusterOnTheTint() throws {
        #expect(try oneHarakaOff(note: "It diverges at letter 4.").share(of: Midad.signSoft) > 0.01)
    }

    /// يُنْصِرُ over يَنْصُرَ with its three letters marked draws more tint than with only
    /// the first: every marked letter gets its own.
    @Test func everyMarkedClusterIsOnTheTint() throws {
        func marked(_ differingClusters: Set<Int>) throws -> RenderedView {
            try RenderedView(
                AnswerDiff(typed: "يُنْصِرُ", typedLabel: "You wrote", expected: "يَنْصُرَ", expectedLabel: "Correct",
                           marking: differingClusters, note: nil)
                    .frame(width: 360).background(Midad.raised)
            )
        }
        let threeLetters = try marked([0, 2, 3]).points(of: Midad.signSoft)
        let firstLetter = try marked([0]).points(of: Midad.signSoft)
        #expect(threeLetters > firstLetter * 2)
    }

    @Test func nothingToMarkDrawsNoSign() throws {
        let diff = try RenderedView(
            AnswerDiff(typed: "يَنْصُرُ", typedLabel: "You wrote", expected: "يَنْصُرُ", expectedLabel: "Correct",
                       marking: [], note: nil)
                .frame(width: 360).background(Midad.raised)
        )
        #expect(!diff.contains(Midad.sign))
        #expect(!diff.contains(Midad.signSoft))
    }

    /// ✕ *You wrote* is the top line, in `wrong`; ✓ *Correct* is the bottom one, in
    /// `correct`. Only the left half is read, where the labels are.
    @Test func theCrossLabelsTheTypedWordAndTheTickTheRightOne() throws {
        let diff = try oneHarakaOff(note: nil)
        let half = CGSize(width: diff.size.width / 2, height: diff.size.height / 2)
        let typedLine = CGRect(origin: .zero, size: half)
        let rightLine = CGRect(origin: CGPoint(x: 0, y: half.height), size: half)
        #expect(diff.share(of: Midad.wrong, in: typedLine) > diff.share(of: Midad.wrong, in: rightLine))
        #expect(diff.share(of: Midad.correct, in: rightLine) > diff.share(of: Midad.correct, in: typedLine))
    }

    /// A diff with these labels and nothing marked, so the labels' colours stand alone.
    private func labelled(typed typedLabel: String, right expectedLabel: String) throws -> RenderedView {
        try RenderedView(
            AnswerDiff(typed: "يَنْصُرُ", typedLabel: typedLabel, expected: "يَنْصُرُ", expectedLabel: expectedLabel,
                       marking: [], note: nil)
                .frame(width: 360).background(Midad.raised)
        )
    }

    /// Each label's word takes its mark's colour, not only the mark: *You wrote* adds
    /// `wrong` and *Correct* adds `correct`.
    @Test func eachLabelIsInItsMarksColour() throws {
        let labels = try labelled(typed: "You wrote", right: "Correct")
        let marksAlone = try labelled(typed: "", right: "")
        #expect(labels.points(of: Midad.correct) > marksAlone.points(of: Midad.correct) + 10)
        #expect(labels.points(of: Midad.wrong) > marksAlone.points(of: Midad.wrong) + 10)
    }
}
