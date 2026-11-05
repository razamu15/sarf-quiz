// The typed-answer diff: which cluster is marked on each line, and that only the mark is red.

import SwiftUI
import Testing
@testable import Awzan

@MainActor
struct AnswerDiffTests {
    @Test func theDivergingClusterIsMarked() {
        #expect(AnswerDiff.markedClusters(divergeAt: 3) == [3])
        #expect(AnswerDiff.markedClusters(divergeAt: 0) == [0])
    }

    /// Nil is "nothing to mark", never a stand-in index.
    @Test func noDivergenceMarksNothing() {
        #expect(AnswerDiff.markedClusters(divergeAt: nil) == [])
    }

    /// يَظْهَرَ against يَظْهَرُ: both lines mark their fourth cluster, the رَ and the رُ,
    /// each with its ḥaraka.
    @Test func bothLinesMarkTheSameClusterWithItsMarks() {
        let marked = AnswerDiff.markedClusters(divergeAt: 3)
        #expect(SignText.runs(of: "يَظْهَرَ", marking: marked) == [
            SignRun(text: "يَظْهَ", isSign: false), SignRun(text: "رَ", isSign: true),
        ])
        #expect(SignText.runs(of: "يَظْهَرُ", marking: marked) == [
            SignRun(text: "يَظْهَ", isSign: false), SignRun(text: "رُ", isSign: true),
        ])
    }

    /// نَصَرَ against نَصَرَتْ: the typed word has no fourth cluster, so only تْ is marked.
    @Test func aShorterTypedWordIsLeftPlain() {
        let marked = AnswerDiff.markedClusters(divergeAt: 3)
        #expect(SignText.runs(of: "نَصَرَ", marking: marked) == [SignRun(text: "نَصَرَ", isSign: false)])
        #expect(SignText.runs(of: "نَصَرَتْ", marking: marked) == [
            SignRun(text: "نَصَرَ", isSign: false), SignRun(text: "تْ", isSign: true),
        ])
    }

    // MARK: What the diff draws

    @Test func aMissMarksItsClusterInSignOnTheTint() throws {
        let diff = try RenderedView(
            AnswerDiff(typed: "يَظْهَرَ", typedLabel: "You wrote", expected: "يَظْهَرُ", expectedLabel: "Correct",
                       divergeAt: 3, note: "It diverges at letter 4.")
                .frame(width: 360).background(Midad.raised)
        )
        #expect(diff.contains(Midad.sign))
        #expect(diff.contains(Midad.signSoft))
    }

    @Test func nothingToMarkDrawsNoSign() throws {
        let diff = try RenderedView(
            AnswerDiff(typed: "يَنْصُرُ", typedLabel: "You wrote", expected: "يَنْصُرُ", expectedLabel: "Correct",
                       divergeAt: nil, note: nil)
                .frame(width: 360).background(Midad.raised)
        )
        #expect(!diff.contains(Midad.sign))
        #expect(!diff.contains(Midad.signSoft))
    }

    /// The labels carry the verdict's colours: ✕ You wrote in wrong, ✓ Correct in correct.
    @Test func theLabelsAreInTheVerdictsColours() throws {
        let diff = try RenderedView(
            AnswerDiff(typed: "يَظْهَرَ", typedLabel: "You wrote", expected: "يَظْهَرُ", expectedLabel: "Correct",
                       divergeAt: 3, note: nil)
                .frame(width: 360).background(Midad.raised)
        )
        #expect(diff.contains(Midad.wrong))
        #expect(diff.contains(Midad.correct))
    }
}
