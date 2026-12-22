// The answer sheet's Mistakes tab: the whole word over a line for each missed row, or the one mistake explained.

import SwiftUI

/// The Mistakes tab's blocks.
///
///     ┌ Your answer makes ─┐ ┌ The word is ───────┐
///     │      يُنَاصَرُ        │ │       تَنْصُرُ         │
///     └────────────────────┘ └────────────────────┘
///     Form                  ✕ III     ✓ I         ›
///     ─────────────────────────────────────────────
///     Voice                 ✕ majhūl  ✓ maʿrūf    ›
///
/// Used by: AnswerSheet, inside its scroll view and in the unseen copy it measures;
/// AnswerSheetMistakesPaneTests.
struct AnswerSheetMistakesPane: View {
    let content: AnswerSheetMistakes.Content

    var body: some View {
        switch content {
        case .one(let rowName, let contents, let tip):
            WhyCardExplanation(title: rowName, contents: contents, tip: tip)
                .frame(maxWidth: .infinity, alignment: .leading)
        case .several(let wholeWords, let lines):
            VStack(alignment: .leading, spacing: Midad.space1) {
                if let wholeWords {
                    WhySideBySide(pickedHead: wholeWords.pickedHead, picked: [], rightHead: wholeWords.rightHead,
                                  right: [], words: wholeWords.words)
                }
                VStack(spacing: 0) {
                    ForEach(Array(lines.enumerated()), id: \.offset) { index, line in
                        if index > 0 {
                            Rectangle()
                                .fill(Midad.line)
                                .frame(height: 1)
                        }
                        AnswerSheetMistakeLineView(line: line)
                    }
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }
}

/// One missed row's line: its name, its words side by side, and a round gold arrow. A tap
/// anywhere on it opens the row's Explain card. Where the words don't fit beside the name,
/// as with three right answers or at the largest text, they go under it.
///
/// Used by: AnswerSheetMistakesPane.
struct AnswerSheetMistakeLineView: View {
    let line: AnswerSheetMistakeLine

    @ScaledMetric(relativeTo: .body) private var arrowSide: CGFloat = 28
    @ScaledMetric(relativeTo: .body) private var arrowSize: CGFloat = 13

    var body: some View {
        if let open = line.open {
            Button(action: open.action) { face }
                .buttonStyle(.plain)
                .accessibilityHint(open.label)
        } else {
            face.accessibilityElement(children: .combine)
        }
    }

    private var face: some View {
        ViewThatFits(in: .horizontal) {
            HStack(spacing: Midad.space2) {
                nameAndFound
                Spacer(minLength: Midad.space2)
                HStack(spacing: Midad.space2) { boxes }
                    .fixedSize()
                arrow
            }
            VStack(alignment: .leading, spacing: Midad.space3) {
                HStack(spacing: Midad.space2) {
                    nameAndFound
                    Spacer(minLength: Midad.space2)
                    arrow
                }
                FlowLayout(lineSpacing: Midad.space3) { boxes }
                    // Room for the first box's mark, which stands out of its left edge.
                    .padding(.leading, 6)
            }
        }
        // Room over the boxes for the marks on their corners.
        .padding(.top, 14)
        .padding(.bottom, 10)
        .contentShape(Rectangle())
    }

    private var nameAndFound: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(line.name.bidiIsolated)
                .fontWeight(.semibold)
                .typeStyle(.body)
                .foregroundStyle(Midad.ink)
            if let found = line.found {
                Text(found.bidiIsolated)
                    .typeStyle(.caption)
                    .foregroundStyle(Midad.correct)
            }
        }
    }

    private var boxes: some View {
        ForEach(Array(line.words.enumerated()), id: \.offset) { _, word in
            // A missed answer's mark is as wide as its box, so the whole line's words sit
            // lower, clear of it.
            AnswerSheetMistakeWordBox(word: word, roomOverWord: line.words.contains { $0.verdict == .missed } ? 11 : 6)
        }
    }

    /// The arrow, whose room is kept on a line that doesn't open, so the words line up.
    private var arrow: some View {
        Image(systemName: "chevron.right")
            .font(.system(size: arrowSize, weight: .bold))
            .foregroundStyle(Midad.onAction)
            .frame(width: arrowSide, height: arrowSide)
            .background(Midad.action, in: Circle())
            .opacity(line.open == nil ? 0 : 1)
            .accessibilityHidden(true)
    }
}

/// One word in its tinted box, its name under it and its verdict on the corner. A missed
/// answer's box is dashed, as its chip is on the card; so is a made-up word's.
///
/// Used by: AnswerSheetMistakeLineView.
private struct AnswerSheetMistakeWordBox: View {
    let word: AnswerSheetMistakeWord
    let roomOverWord: CGFloat

    @ScaledMetric(relativeTo: .body) private var leastWidth: CGFloat = 78
    /// A word's line, kept by a long word that shrinks, so the names under two words line up.
    @ScaledMetric(relativeTo: .body) private var wordHeight = TypeStyle.arabicCell.lineHeight

    var body: some View {
        let shape = RoundedRectangle(cornerRadius: Midad.radiusSm, style: .continuous)
        VStack(spacing: 0) {
            Text(WhySideBySide.marked(word.word, ink: letterInk))
                .typeStyle(.arabicCell)
                .foregroundStyle(Midad.ink)
                .lineLimit(1)
                .minimumScaleFactor(0.5)
                .frame(minHeight: wordHeight)
            Text(word.name.bidiIsolated)
                .typeStyle(.caption)
                .foregroundStyle(Midad.inkMuted)
                .multilineTextAlignment(.center)
        }
        .padding(.horizontal, Midad.space2)
        .padding(.top, roomOverWord)
        .padding(.bottom, Midad.space1)
        .frame(minWidth: leastWidth, maxHeight: .infinity)
        .background(fill, in: shape)
        .overlay { if let border { shape.strokeBorder(border, style: StrokeStyle(lineWidth: 1.5, dash: [5, 4])) } }
        .chipVerdictBadge(mark, word: word.verdict == .missed ? AnswerState.missed.verdictText(followsLabel: false) : nil,
                          on: Midad.raised)
        .accessibilityElement(children: .combine)
    }

    private var mark: VerdictMark {
        switch word.verdict {
        case .wrong, .madeUp:  .cross
        case .right, .missed:  .tick
        }
    }

    private var letterInk: Color {
        switch word.verdict {
        case .wrong, .madeUp:  Midad.sign
        case .right, .missed:  Midad.correct
        }
    }

    private var fill: Color {
        switch word.verdict {
        case .wrong:           Midad.wrongSoft
        case .right:           Midad.correctSoft
        case .madeUp, .missed: .clear
        }
    }

    /// The dashed edge; nil for a filled box, which has none.
    private var border: Color? {
        switch word.verdict {
        case .madeUp:        Midad.lineStrong
        case .missed:        Midad.correct
        case .wrong, .right: nil
        }
    }
}

// MARK: - Previews

@MainActor private func paneSample() -> some View {
    AnswerSheetMistakesPane(content: AnswerSheetBenchSamples.threeMistakes)
        .frame(width: 335)
        .padding(Midad.space4)
        .background(Midad.raised)
}

#Preview("AnswerSheetMistakesPane", traits: .sizeThatFitsLayout) { paneSample() }

#Preview("AnswerSheetMistakesPane · Night", traits: .sizeThatFitsLayout) { paneSample().preferredColorScheme(.dark) }

#Preview("AnswerSheetMistakesPane · largest text", traits: .sizeThatFitsLayout) {
    paneSample().environment(\.dynamicTypeSize, .accessibility5)
}
