// The answer sheet's middle: a typed miss's diff, the explanation, and the tips with their one lightbulb.

import SwiftUI

/// The blocks between the answer sheet's head and Continue: a typed miss's diff,
/// the explanation, then the tips under a rule, the lightbulb beside the first.
///
///     (a typed answer's diff, on a miss)
///     تَنْصُرُ — Form I · فِعْل مُضَارِع · مَعْرُوف · مَرْفُوع · هِيَ, from نَصَرَ يَنْصُرُ.
///     ─────────────
///     💡 The تـ prefix serves both هِيَ and أَنْتَ.
///
/// CHOICE: a view of its own, so the sheet can scroll it between the head and
/// Continue, and a test can draw it outside the scroll view, which an offscreen
/// drawing leaves blank.
///
/// Used by: AnswerSheet, inside its scroll view and in the unseen copy it measures;
/// AnswerSheetTests.
struct AnswerSheetDetails: View {
    let diff: AnswerDiff?
    let explanation: String
    /// Two at most, as drawn: AnswerSheet.drawnTips(_:).
    let tips: [AnswerSheetTip]

    @ScaledMetric(relativeTo: .body) private var lightbulbSize: CGFloat = 15

    var body: some View {
        VStack(alignment: .leading, spacing: Midad.space3) {
            if let diff { diff }
            RunningText(explanation, style: .body, arabicStyle: .arabicBody, arabicInk: Midad.ink)
                .foregroundStyle(Midad.ink)
            if !tips.isEmpty { tipList }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var tipList: some View {
        VStack(alignment: .leading, spacing: Midad.space2) {
            ForEach(Array(tips.enumerated()), id: \.offset) { _, tip in
                HStack(alignment: .firstTextBaseline, spacing: Midad.space2) {
                    // The second tip keeps the lightbulb's column, so both line up.
                    Image(systemName: "lightbulb")
                        .font(.system(size: lightbulbSize))
                        .foregroundStyle(Midad.inkMuted)
                        .opacity(tip.hasLightbulb ? 1 : 0)
                        .accessibilityHidden(true)
                    // CHOICE: `body` (15/22); the design's tip is 14/21, which no style holds.
                    RunningText(tip.text, style: .body, arabicStyle: .arabicBody, arabicInk: Midad.ink)
                        .foregroundStyle(Midad.inkMuted)
                }
            }
        }
        .padding(.top, Midad.space3)
        .frame(maxWidth: .infinity, alignment: .leading)
        .overlay(alignment: .top) { Rectangle().fill(Midad.line).frame(height: 1) }
    }
}
