// The small round ✓ or ✕ on a graded chip's top left corner, or a ✓ with `missed`.

import SwiftUI

/// A graded chip's verdict, sitting on its top edge at the left, half in and half out, so
/// a chip is the same width before and after Check.
///
///     ✓ filled in `correct`       a right chip that was picked
///     ✕ filled in `wrong`         a wrong chip that was picked
///     ✓ missed, in `correctSoft`  a right chip left out
///
/// Used by: Chip, over an answer chip; AnswerSheetMistakeWord, over a word in the answer
/// sheet's list of mistakes.
struct ChipVerdictBadge: View {
    let mark: VerdictMark
    /// `missed`; nil draws the mark alone.
    let word: String?
    /// The colour behind the chip, which rings the badge.
    let ground: Color

    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    var body: some View {
        // Any bigger and it covers the name on the chip. The cap is set by hand because
        // `dynamicTypeSize(_:)` crashes inside an aligned overlay.
        ChipVerdictBadgeFace(mark: mark, word: word, ground: ground)
            .environment(\.dynamicTypeSize, min(dynamicTypeSize, .accessibility1))
    }
}

/// The badge's drawing, at the text size it is given.
///
/// Used by: ChipVerdictBadge.
private struct ChipVerdictBadgeFace: View {
    let mark: VerdictMark
    let word: String?
    let ground: Color

    @ScaledMetric(relativeTo: .caption) private var markSize: CGFloat = 9
    @ScaledMetric(relativeTo: .caption) private var side: CGFloat = 18

    var body: some View {
        HStack(spacing: 3) {
            Image(systemName: mark.symbolName)
                .font(.system(size: markSize, weight: .heavy))
                .accessibilityLabel(mark.accessibilityName)
            if let word {
                Text(word)
                    .fontWeight(.semibold)
                    .typeStyle(.caption)
                    .lineLimit(1)
            }
        }
        .foregroundStyle(word == nil ? Midad.raised : mark.color)
        .padding(.horizontal, word == nil ? 0 : 6)
        .frame(minWidth: side, minHeight: side, maxHeight: side)
        .background(word == nil ? mark.color : Midad.correctSoft, in: Capsule())
        // The ring keeps it clear of the chip's border.
        .background(Capsule().inset(by: -1.5).fill(ground))
        .fixedSize()
    }
}

extension View {
    /// Puts a verdict badge on this view's top left corner; nil puts none.
    ///
    /// Used by: Chip; AnswerSheetMistakeWord.
    func chipVerdictBadge(_ mark: VerdictMark?, word: String?, on ground: Color) -> some View {
        overlay(alignment: .topLeading) {
            if let mark {
                ChipVerdictBadge(mark: mark, word: word, ground: ground)
                    .offset(x: -5, y: -9)
            }
        }
    }
}

#Preview("ChipVerdictBadge · every one", traits: .sizeThatFitsLayout) {
    HStack(spacing: Midad.space3) {
        ChipVerdictBadge(mark: .tick, word: nil, ground: Midad.ground)
        ChipVerdictBadge(mark: .cross, word: nil, ground: Midad.ground)
        ChipVerdictBadge(mark: .tick, word: "missed", ground: Midad.ground)
    }
    .padding(Midad.space4)
    .background(Midad.ground)
}
