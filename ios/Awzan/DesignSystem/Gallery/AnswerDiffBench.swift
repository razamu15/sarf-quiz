// The gallery's pages for the typed-answer diff: one ḥaraka wrong, three wrong, and letters that don't line up, in Paper and in Night.

import SwiftUI

/// The typed-answer diff for يَنْصُرَ, three ways: one ḥaraka wrong, three wrong, and a
/// letter more, where the wrong ḥarakāt before it and the extra letter are marked.
///
/// CHOICE: a bench of its own with a Night page, as the quiz's pages fill their file and
/// the agents' simulator draws the gallery in Paper whatever its appearance. Its ids are
/// `answer-diff` and `answer-diff-night`.
///
/// Used by: DesignSystemGallery, through `benches`.
struct AnswerDiffBench: View {
    /// One page. The raw value is the name a screenshot asks for.
    enum Page: String, CaseIterable {
        case paper = "answer-diff"
        case night = "answer-diff-night"

        var title: String {
            switch self {
            case .paper: "Answer diff · every wrong ḥaraka"
            case .night: "Answer diff · every wrong ḥaraka, Night"
            }
        }
    }

    /// Every page as a gallery bench, in the page's order.
    ///
    /// Used by: DesignSystemGallery's `benches`.
    static var benches: [GalleryBench] {
        Page.allCases.map { page in
            GalleryBench(id: page.rawValue, title: page.title) { AnswerDiffBench(page: page) }
        }
    }

    let page: Page

    var body: some View {
        VStack(alignment: .leading, spacing: Midad.space4) {
            caption("one ḥaraka wrong: the last letter")
            AnswerDiff(typed: "يَنْصُرُ", typedLabel: "You wrote", expected: "يَنْصُرَ", expectedLabel: "Correct",
                       marking: [3], note: "It diverges at letter 4.")
            caption("three ḥarakāt wrong: each letter marked")
            AnswerDiff(typed: "يُنْصِرُ", typedLabel: "You wrote", expected: "يَنْصُرَ", expectedLabel: "Correct",
                       marking: [0, 2, 3], note: "3 letters differ.")
            caption("a letter more: the two wrong ḥarakāt before it, and the و")
            AnswerDiff(typed: "يَنْصِرُوا", typedLabel: "You wrote", expected: "يَنْصُرَ", expectedLabel: "Correct",
                       marking: [2, 3, 4], note: "3 letters differ.")
        }
        // The colour scheme reaches the whole page, not only this bench.
        .preferredColorScheme(page == .night ? .dark : nil)
    }

    private func caption(_ text: String) -> some View {
        RunningText(text, style: .caption, arabicStyle: .arabicLabel, arabicInk: Midad.inkMuted)
            .foregroundStyle(Midad.inkMuted)
    }
}
