// The small card of one callout: its bold line, its sentence, which step it is, Skip and Next.

import SwiftUI

/// One callout's card: a bold line, one plain sentence, `1 of 3`, Skip and Next (Done on
/// the last step). VoiceOver moves to its bold line when it appears, and can leave it for
/// the quiz behind, which stays in reach.
///
///     Answer every row
///     Each row is one fact about the word. Some take more than one answer.
///     1 of 3                      Skip  [ Next ]
///
/// Used by: QuizGuideLayer.
struct QuizGuideCard: View {
    let shown: QuizGuideShownStep
    let next: () -> Void
    let skip: () -> Void

    @AccessibilityFocusState private var isTitleFocused: Bool

    var body: some View {
        let shape = RoundedRectangle(cornerRadius: Midad.radiusMd, style: .continuous)
        VStack(alignment: .leading, spacing: Midad.space1) {
            Text(shown.callout.title)
                .typeStyle(.headline)
                .foregroundStyle(Midad.ink)
                .accessibilityAddTraits(.isHeader)
                .accessibilityFocused($isTitleFocused)
            Text(shown.callout.line)
                .typeStyle(.body)
                .foregroundStyle(Midad.inkMuted)
            // The buttons go under the count when the row is too wide, as at the largest sizes.
            ViewThatFits(in: .horizontal) {
                HStack(spacing: Midad.space3) {
                    count
                    Spacer(minLength: 0)
                    buttons
                }
                VStack(alignment: .leading, spacing: Midad.space2) {
                    count
                    buttons
                }
            }
            .padding(.top, Midad.space2)
        }
        .fixedSize(horizontal: false, vertical: true)
        .padding(.vertical, Midad.space3)
        .padding(.horizontal, Midad.space4)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Midad.raised, in: shape)
        .midadShadow(.sheet, in: shape)
        .accessibilityElement(children: .contain)
        .onAppear { isTitleFocused = true }
        .onChange(of: shown) { isTitleFocused = true }
    }

    /// Which step this is: `1 of 3`.
    private var count: some View {
        Text(QuizGuideWording.stepCount(shown.number, of: shown.count))
            .typeStyle(.caption)
            .foregroundStyle(Midad.inkMuted)
    }

    /// Skip, then Next, or Done on the last step.
    private var buttons: some View {
        HStack(spacing: Midad.space2) {
            Button(QuizGuideWording.skip, action: skip)
                .buttonStyle(.midadQuiet)
            Button(shown.isLast ? QuizGuideWording.done : QuizGuideWording.next, action: next)
                .buttonStyle(.midadSmall)
        }
    }
}
