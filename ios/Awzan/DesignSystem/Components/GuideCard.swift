// The small card of one guide step: its bold line, its sentence, which step it is, Skip and Next.

import SwiftUI

/// One guide step's card: a bold line, one plain sentence, `1 of 4`, Skip and Next (Done
/// on the last step). VoiceOver moves to its bold line when it appears.
///
///     Answer every row
///     Each row is one fact about the word. Some take more than one answer.
///     1 of 4                      Skip  [ Next ]
///
/// Used by: QuizGuideLayer, PracticeGuideLayer.
struct GuideCard: View {
    let title: String
    let line: String
    /// Its place, from 1.
    let number: Int
    /// How many steps the guide has.
    let count: Int
    let next: () -> Void
    let skip: () -> Void

    @AccessibilityFocusState private var isTitleFocused: Bool

    var body: some View {
        let shape = RoundedRectangle(cornerRadius: Midad.radiusMd, style: .continuous)
        VStack(alignment: .leading, spacing: Midad.space1) {
            Text(title)
                .typeStyle(.headline)
                .foregroundStyle(Midad.ink)
                .accessibilityAddTraits(.isHeader)
                .accessibilityFocused($isTitleFocused)
            Text(line)
                .typeStyle(.body)
                .foregroundStyle(Midad.inkMuted)
            // The buttons go under the count when the row is too wide, as at the largest sizes.
            ViewThatFits(in: .horizontal) {
                HStack(spacing: Midad.space3) {
                    stepCount
                    Spacer(minLength: 0)
                    buttons
                }
                VStack(alignment: .leading, spacing: Midad.space2) {
                    stepCount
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
        .onChange(of: number) { isTitleFocused = true }
        .onChange(of: title) { isTitleFocused = true }
    }

    /// Which step this is: `1 of 4`.
    private var stepCount: some View {
        Text(GuideWording.stepCount(number, of: count))
            .typeStyle(.caption)
            .foregroundStyle(Midad.inkMuted)
    }

    /// Skip, then Next, or Done on the last step.
    private var buttons: some View {
        HStack(spacing: Midad.space2) {
            Button(GuideWording.skip, action: skip)
                .buttonStyle(.midadQuiet)
            Button(number == count ? GuideWording.done : GuideWording.next, action: next)
                .buttonStyle(.midadSmall)
        }
    }
}
