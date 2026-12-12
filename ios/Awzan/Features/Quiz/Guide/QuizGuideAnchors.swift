// Where each callout target sits on the Quiz screen, as SwiftUI lays it out.

import SwiftUI

/// The bounds of every target the Quiz screen has marked, gathered up the view tree,
/// so the callout layer can read where each one is drawn now.
///
/// Used by: quizGuideAnchor(_:) (sets one), the Quiz screen's guide overlay (reads them all).
struct QuizGuideAnchors: PreferenceKey {
    static let defaultValue: [QuizGuideTarget: Anchor<CGRect>] = [:]

    static func reduce(value: inout [QuizGuideTarget: Anchor<CGRect>],
                       nextValue: () -> [QuizGuideTarget: Anchor<CGRect>]) {
        value.merge(nextValue()) { first, _ in first }
    }
}

extension View {
    /// Marks this view as a callout target; nil marks nothing, for a row that is not the
    /// one a target names.
    ///
    ///     AxisGroup(…).quizGuideAnchor(row.axis == rows.first?.axis ? .firstParseRow : nil)
    ///
    /// Used by: the Quiz screen (Check, the sheet, the card, the typed field) and
    /// QuizParseAnswers (the first row, the first row with an Explain button).
    func quizGuideAnchor(_ target: QuizGuideTarget?) -> some View {
        transformAnchorPreference(key: QuizGuideAnchors.self, value: .bounds) { anchors, bounds in
            if let target { anchors[target] = bounds }
        }
    }
}
