// One question of a session, as its row shows it: the word, right or wrong, and what a miss said or a right answer reads as.

import SwiftUI

// CHOICE: what a miss said is the miss card's own: the same sentences, and a typed
// miss's word with its differing letter marked, as Results' card shows them.
/// One readable question of a session, as a row that opens it: the word, its ✓
/// or ✕, and under it what a miss gave beside what was right, or a right
/// answer's readings. The whole row takes the tap.
///
///     تَنْصُرُ                                                  ✕ ›
///     Who the doer can be — you said she; it is she and you (m).
///     كَتَبْنَا                                                  ✓ ›
///     “we wrote”
///
/// Used by: HistoryQuestionListSection, inside its group, for each readable question.
struct HistoryQuestionRow: View {
    let row: HistorySessionModel.ReadableQuestionRow
    /// What the row's tap does: the session screen pushes its question.
    let open: () -> Void

    @ScaledMetric(relativeTo: .body) private var markSize: CGFloat = 15
    @ScaledMetric(relativeTo: .body) private var chevronSize: CGFloat = 14

    var body: some View {
        Button(action: open) {
            HStack(alignment: .firstTextBaseline, spacing: Midad.space3) {
                VStack(alignment: .leading, spacing: Midad.space1) {
                    word
                    lines
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                row.verdict.image(size: markSize)
                Image(systemName: "chevron.right")
                    .font(.system(size: chevronSize, weight: .semibold))
                    .foregroundStyle(Midad.inkFaint)
                    .accessibilityHidden(true)
            }
            .padding(.horizontal, Midad.space4)
            .padding(.vertical, Midad.space2)
            .frame(maxWidth: .infinity, minHeight: ListRow.minHeight, alignment: .leading)
            // CHOICE: the whole row takes the tap, not only its text.
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        // The sentences run English first; the mark and chevron stay on the right.
        .environment(\.layoutDirection, .leftToRight)
        .accessibilityElement(children: .combine)
    }

    /// The word, with a typed miss's differing letters marked, as the miss card marks them.
    ///
    /// Used by: the body.
    @ViewBuilder
    private var word: some View {
        switch row.said {
        case .typed(_, let differingClusters)?:
            SignText(row.word, marking: differingClusters, style: .arabicBody, signStyle: .lettersOnTint)
                .foregroundStyle(Midad.ink)
        case .choice?, .parse?, nil:
            Text(row.word.bidiIsolated)
                .typeStyle(.arabicBody)
                .foregroundStyle(Midad.ink)
        }
    }

    /// Under the word: what a miss said, or a right answer's readings.
    ///
    /// Used by: the body.
    @ViewBuilder
    private var lines: some View {
        switch row.said {
        case .typed(let text, let differingClusters)?:
            HStack(alignment: .firstTextBaseline, spacing: Midad.space1) {
                Text(QuizCopy.typedLabel)
                    .typeStyle(.body)
                    .foregroundStyle(Midad.inkMuted)
                // A word typed shorter than the differing letter shows no mark here; the word above marks it.
                SignText(text, marking: differingClusters, style: .arabicBody, signStyle: .lettersOnTint)
                    .foregroundStyle(Midad.ink)
            }
        case let said?:
            ForEach(Array(said.sentences.enumerated()), id: \.offset) { _, phrases in
                SaidSentence(phrases: phrases)
            }
        case nil:
            if let readingLine = row.readingLine {
                Text(readingLine.bidiIsolated)
                    .typeStyle(.gloss)
                    .foregroundStyle(Midad.inkMuted)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }
}
