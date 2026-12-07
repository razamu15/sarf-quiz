// A typed answer that missed, stacked over the right word, with the letters they differ at marked.

import SwiftUI

/// The typed word over the right one, both right-aligned, each with its label and mark,
/// and the clusters where they differ on a `signSoft` tint in both. A note under them
/// says where they first differ.
///
///     ✕ You wrote   يَنْصِرُ        (صِ and رُ marked)
///     ✓ Correct     يَنْصُرَ        (صُ and رَ marked)
///     It diverges at letter 3.
///
/// Used by: QuizAnswerSheetSection, for a typed miss in AnswerSheet's diff slot;
/// HistoryQuestionContent; the gallery's QuizComponentsBench.
public struct AnswerDiff: View {
    private let typed: String
    private let typedLabel: String
    private let expected: String
    private let expectedLabel: String
    private let differingClusters: Set<Int>
    private let note: String?

    @ScaledMetric(relativeTo: .caption) private var markSize: CGFloat = 14

    /// - Parameters:
    ///   - typed: what was typed: `يَنْصِرُ`.
    ///   - typedLabel: its label: `You wrote`.
    ///   - expected: the right word: `يَنْصُرَ`.
    ///   - expectedLabel: its label: `Correct`.
    ///   - differingClusters: the clusters, counted from 0, marked on both lines: `[2, 3]`.
    ///     Empty marks nothing. The shorter word may have no cluster at an index, and
    ///     SignText then marks nothing there: نَصَرَ against نَصَرَتْ marks only the تْ.
    ///   - note: the line under the words, or nil for none.
    public init(
        typed: String, typedLabel: String,
        expected: String, expectedLabel: String,
        marking differingClusters: Set<Int>, note: String?
    ) {
        precondition(differingClusters.allSatisfy { $0 >= 0 }, "a cluster index is never negative: \(differingClusters)")
        self.typed = typed
        self.typedLabel = typedLabel
        self.expected = expected
        self.expectedLabel = expectedLabel
        self.differingClusters = differingClusters
        self.note = note
    }

    public var body: some View {
        // CHOICE: 4pt between the lines, so the two marked clusters' tints don't touch.
        // The design has none, because its tint is the glyph's height, not the line's.
        Grid(alignment: .leading, horizontalSpacing: Midad.space4, verticalSpacing: Midad.space1) {
            line(.cross, typedLabel, typed, differingClusters)
            line(.tick, expectedLabel, expected, differingClusters)
            if let note {
                GridRow {
                    // CHOICE: `caption` (12/500); the design's note is 13/500, which no style holds.
                    RunningText(note, style: .caption, arabicStyle: .arabicLabel, arabicInk: Midad.sign)
                        .foregroundStyle(Midad.inkMuted)
                        .padding(.top, Midad.space1)
                        .padding(.bottom, Midad.space2)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .overlay(alignment: .top) { Rectangle().fill(Midad.line).frame(height: 1) }
                        .gridCellColumns(2)
                }
            }
        }
        .padding(.vertical, Midad.space2)
        .padding(.horizontal, Midad.space4)
        .background(Midad.ground, in: RoundedRectangle(cornerRadius: Midad.radiusMd, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: Midad.radiusMd, style: .continuous).strokeBorder(Midad.line, lineWidth: 1))
        // The labels lead on the left; the words sit on the right.
        .environment(\.layoutDirection, .leftToRight)
    }

    private func line(_ mark: VerdictMark, _ label: String, _ word: String, _ marked: Set<Int>) -> some View {
        GridRow {
            HStack(spacing: 6) {
                mark.image(size: markSize)
                Text(label)
                    // CHOICE: `caption` (12/500); the design's label is 12/600, which no style holds.
                    .typeStyle(.caption)
                    .foregroundStyle(mark.color)
            }
            .fixedSize()
            SignText(word, marking: marked, style: .arabicTitle, signStyle: .lettersOnTint)
                .foregroundStyle(Midad.ink)
                .frame(maxWidth: .infinity, alignment: .trailing)
        }
        .accessibilityElement(children: .combine)
    }
}

// MARK: - Previews

@MainActor private func diffSamples() -> some View {
    VStack(spacing: Midad.space4) {
        // One ḥaraka off, at the fourth letter.
        AnswerDiff(typed: "يَظْهَرَ", typedLabel: "You wrote", expected: "يَظْهَرُ", expectedLabel: "Correct",
                   marking: [3], note: "It diverges at letter 4.")
        // Two ḥarakāt off, at the third and fourth letters.
        AnswerDiff(typed: "يَنْصِرُ", typedLabel: "You wrote", expected: "يَنْصُرَ", expectedLabel: "Correct",
                   marking: [2, 3], note: "It diverges at letter 3.")
        // The typed word stops short: only the longer word has a letter there.
        AnswerDiff(typed: "نَصَرَ", typedLabel: "You wrote", expected: "نَصَرَتْ", expectedLabel: "Correct",
                   marking: [3], note: "It diverges at letter 4.")
        // Nothing to mark, and no note.
        AnswerDiff(typed: "يَنْصُرُ", typedLabel: "You wrote", expected: "يَنْصُرُ", expectedLabel: "Correct",
                   marking: [], note: nil)
    }
    .frame(width: 360)
    .padding(Midad.space4)
    .background(Midad.raised)
}

#Preview("AnswerDiff · every state", traits: .sizeThatFitsLayout) { diffSamples() }

#Preview("AnswerDiff · Night", traits: .sizeThatFitsLayout) {
    diffSamples().preferredColorScheme(.dark)
}

#Preview("AnswerDiff · largest text", traits: .sizeThatFitsLayout) {
    diffSamples().environment(\.dynamicTypeSize, .accessibility5)
}
