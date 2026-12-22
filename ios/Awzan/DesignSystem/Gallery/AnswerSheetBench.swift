// The gallery's pages for the answer sheet: short after a miss and after a right answer, with the pull bar, tall for each kind of word, a long word, right, a typed miss, in Night and at the largest text.

import SwiftUI

/// The answer sheet, a page at a time: يُقَدِّمَانِ short with See why on its pull bar,
/// docked under a scroll view as the quiz docks it, and مُسْتَمِدّ short with See the word;
/// then يُقَدِّمَانِ tall; تَنْصُرُ, a Form I word;
/// يَسْتَغْفِرُونَ, the widest word, beside its verb and, at a large text size, over it;
/// مُسْتَمِدّ answered right; يَظْهَرَ written
/// for يَظْهَرُ; and يُقَدِّمَانِ tall in Night and at the largest text.
///
/// CHOICE: a bench of its own, as the quiz's pages fill their file. Its ids start
/// `answer-sheet-`, which the screenshot script takes.
///
/// Used by: DesignSystemGallery, through `benches`.
struct AnswerSheetBench: View {
    /// One page. The raw value is the name a screenshot asks for.
    ///
    /// Used by: `benches`, the body's switch, and AnswerSheetBenchTests.
    enum Page: String, CaseIterable {
        case shortMiss = "answer-sheet-short-miss"
        case shortRight = "answer-sheet-short-right"
        case shortMistakes = "answer-sheet-short-mistakes"
        case mistakes = "answer-sheet-mistakes"
        case mistakesNight = "answer-sheet-mistakes-night"
        case mistakesLargest = "answer-sheet-mistakes-largest"
        case formII = "answer-sheet-form-ii"
        case formI = "answer-sheet-form-i"
        case longWord = "answer-sheet-long-word"
        case longWordLargeText = "answer-sheet-long-word-large-text"
        case right = "answer-sheet-right"
        case writeMiss = "answer-sheet-write-miss"
        case night = "answer-sheet-night"
        case largest = "answer-sheet-largest"

        var title: String {
            switch self {
            case .shortMiss: "Answer sheet · short, after a miss"
            case .shortRight: "Answer sheet · short, after a right answer"
            case .shortMistakes: "Answer sheet · short, with mistakes"
            case .mistakes: "Answer sheet · three mistakes"
            case .mistakesNight: "Answer sheet · three mistakes, Night"
            case .mistakesLargest: "Answer sheet · three mistakes, largest text"
            case .formII: "Answer sheet · a Form II word"
            case .formI: "Answer sheet · a Form I word"
            case .longWord: "Answer sheet · a long word"
            case .longWordLargeText: "Answer sheet · a long word, large text"
            case .right: "Answer sheet · right"
            case .writeMiss: "Answer sheet · a Write the word miss"
            case .night: "Answer sheet · Night"
            case .largest: "Answer sheet · largest text"
            }
        }
    }

    /// Every page as a gallery bench, in the page's order.
    ///
    /// Used by: DesignSystemGallery's `benches`, and AnswerSheetBenchTests.
    static var benches: [GalleryBench] {
        Page.allCases.map { page in
            GalleryBench(id: page.rawValue, title: page.title) { AnswerSheetBench(page: page) }
        }
    }

    let page: Page

    var body: some View {
        switch page {
        case .shortMiss:
            insetUnderAScrollView(AnswerSheetBenchSamples.formII(AnswerSheetBenchSamples.short))
        case .shortRight:
            insetUnderAScrollView(AnswerSheetBenchSamples.right(AnswerSheetBenchSamples.shortRight))
        case .shortMistakes:
            insetUnderAScrollView(AnswerSheetBenchSamples.mistakes(AnswerSheetBenchSamples.short))
        case .mistakes: docked(AnswerSheetBenchSamples.mistakes(AnswerSheetBenchSamples.tall))
        case .mistakesNight:
            docked(AnswerSheetBenchSamples.mistakes(AnswerSheetBenchSamples.tall))
                .preferredColorScheme(.dark)
        case .mistakesLargest:
            docked(AnswerSheetBenchSamples.mistakes(AnswerSheetBenchSamples.tall))
                .environment(\.dynamicTypeSize, .accessibility5)
        case .formII: docked(AnswerSheetBenchSamples.formII(AnswerSheetBenchSamples.tall))
        case .formI: docked(AnswerSheetBenchSamples.formI())
        case .longWord: docked(AnswerSheetBenchSamples.longWord())
        case .longWordLargeText:
            docked(AnswerSheetBenchSamples.longWord())
                .environment(\.dynamicTypeSize, .accessibility1)
        case .right: docked(AnswerSheetBenchSamples.right(AnswerSheetBenchSamples.tall))
        case .writeMiss: docked(AnswerSheetBenchSamples.writeMiss())
        case .night:
            docked(AnswerSheetBenchSamples.formII(AnswerSheetBenchSamples.tall))
                // The colour scheme reaches the whole page, not only this bench.
                .preferredColorScheme(.dark)
        case .largest:
            docked(AnswerSheetBenchSamples.formII(AnswerSheetBenchSamples.tall))
                .environment(\.dynamicTypeSize, .accessibility5)
        }
    }

    /// The sheet as the quiz screen docks it: the bottom inset of a scroll view of
    /// stand-in rows, so the picture shows the pull bar over them.
    private func insetUnderAScrollView(_ sheet: AnswerSheet) -> some View {
        ScrollView {
            VStack(spacing: Midad.space3) {
                ForEach(0..<8, id: \.self) { _ in
                    RoundedRectangle(cornerRadius: Midad.radiusMd)
                        .fill(Midad.raised)
                        .frame(height: 56)
                }
            }
            .padding(Midad.space4)
        }
        .safeAreaInset(edge: .bottom, spacing: 0) { sheet }
        .frame(height: 520)
        .background(Midad.ground)
    }

    /// The sheet at its own height on a page of ground.
    private func docked(_ sheet: AnswerSheet) -> some View {
        sheet
            .padding(.top, Midad.space6)
            .background(Midad.ground)
    }
}
