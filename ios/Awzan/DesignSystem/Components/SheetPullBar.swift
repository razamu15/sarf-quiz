// The answer sheet's top edge: a tinted band with the grab handle, an up chevron and what pulling it shows.

import SwiftUI

/// A tinted band the width of the sheet, its top corners the sheet's own: the grab
/// handle, and under it an up chevron with its words. As the sheet opens the words fade
/// and a down chevron takes their place, so a tall sheet's band says it closes.
///
///     ╭──────────────── ▬ ────────────────╮
///     │            ⌃ See why               │   short, after a miss
///     ├────────────────────────────────────┤
///     ✕ Not quite                [▦ Full table]
///
/// It is part of the sheet, so it moves with it and never trails it. A tap does
/// `action`; VoiceOver reads it as one button.
///
/// Used by: SheetSurface, which draws it as its `pullBar` bar; AnswerSheet, which makes
/// one for its height.
public struct SheetPullBar: View {
    /// What the band says while the sheet is short: `See why` or `See the word`. Nil on a
    /// tall sheet, whose band shows its down chevron alone.
    let words: String?
    /// How far open the sheet stands, from 0 short to 1 tall; the words fade by it.
    let openness: CGFloat
    /// What VoiceOver calls the button: the words, or what closing does.
    let label: String
    let action: () -> Void

    @ScaledMetric(relativeTo: .footnote) private var chevronSize: CGFloat = 12

    public init(words: String?, openness: CGFloat, label: String, action: @escaping () -> Void) {
        self.words = words
        self.openness = openness
        self.label = label
        self.action = action
    }

    public var body: some View {
        Button(action: action) {
            VStack(spacing: Midad.space1) {
                // CHOICE: the design's own grab bar, 36 by 5, as the still bar has.
                Capsule()
                    .fill(Midad.lineStrong)
                    .frame(width: 36, height: 5)
                ZStack {
                    // A blank line in the words' style, so a tall sheet's band, with no words,
                    // keeps a short one's height.
                    Text(" ").typeStyle(.label).hidden()
                    if let words {
                        HStack(spacing: Midad.space1) {
                            chevron("chevron.up")
                            Text(words.bidiIsolated)
                                .typeStyle(.label)
                                .lineLimit(1)
                        }
                        .opacity(Self.wordsOpacity(openness: openness))
                    }
                    chevron("chevron.down")
                        .opacity(1 - Self.wordsOpacity(openness: openness))
                }
                .foregroundStyle(Midad.selectLine)
                .frame(maxWidth: .infinity)
            }
            .padding(.top, Midad.space2)
            .padding(.bottom, Midad.space2)
            .background(Midad.selectSoft)
            .overlay(alignment: .bottom) { Rectangle().fill(Midad.line).frame(height: 1) }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(label)
    }

    private func chevron(_ name: String) -> some View {
        Image(systemName: name)
            .font(.system(size: chevronSize, weight: .semibold))
            .accessibilityHidden(true)
    }

    /// How much of the words shows at this openness: all of them at rest short, gone half
    /// way open, so they never linger while a finger drags the sheet up.
    ///
    ///     openness 0      1
    ///     openness 0.25   0.5
    ///     openness 0.5    0
    ///
    /// Used by: the body, and SheetPullBarTests.
    nonisolated static func wordsOpacity(openness: CGFloat) -> CGFloat {
        min(1, max(0, 1 - openness * 2))
    }
}
