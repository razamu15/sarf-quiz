// An Explain card shrunk to a strip: the row's name and its answers, each with its mark, on as few lines as they need.

import SwiftUI

/// What is left of an Explain card while the table is open under it.
///
///     Pronoun   ✓ she هِيَ   ＋ you (m) أَنْتَ
///     Gender    ✕ masculine مُذَكَّر   ✓ feminine مُؤَنَّث
///
/// The answers run on after the name and wrap. A wrong pick's name is struck through, as
/// its chip is.
///
/// Used by: WhyCard, as its strip, and hidden to measure it.
struct WhyCardStrip: View {
    let title: String
    let answers: [WhyCardStripAnswer]

    @ScaledMetric(relativeTo: .body) private var markSize: CGFloat = 12

    var body: some View {
        FlowLayout(spacing: Midad.space3, lineSpacing: 0) {
            Text(title.bidiIsolated)
                .typeStyle(.headline)
                .foregroundStyle(Midad.ink)
            ForEach(Array(answers.enumerated()), id: \.offset) { _, answer in
                HStack(alignment: .firstTextBaseline, spacing: Midad.space1) {
                    mark(answer.mark)
                    name(answer)
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .environment(\.layoutDirection, .leftToRight)
    }

    /// ✓ and ＋ in the right colour, ✕ in the wrong one, as on the card and the chips behind.
    private func mark(_ mark: WhyCardStripAnswer.Mark) -> some View {
        let look: (symbolName: String, ink: Color) = switch mark {
        case .right:  (VerdictMark.tick.symbolName, VerdictMark.tick.color)
        case .missed: ("plus", Midad.correct)
        case .wrong:  (VerdictMark.cross.symbolName, VerdictMark.cross.color)
        }
        return Image(systemName: look.symbolName)
            .font(.system(size: markSize, weight: .bold))
            .foregroundStyle(look.ink)
    }

    @ViewBuilder
    private func name(_ answer: WhyCardStripAnswer) -> some View {
        if let latin = answer.label.numeral ?? answer.label.english {
            Text(latin.bidiIsolated)
                .strikethrough(answer.mark == .wrong)
                .typeStyle(.body)
                .foregroundStyle(Midad.ink)
        }
        if let arabic = answer.label.arabic {
            Text(arabic.bidiIsolated)
                .typeStyle(.arabicLabel)
                .foregroundStyle(Midad.inkMuted)
                // The Arabic face's own line is taller than the strip has room for.
                .padding(.vertical, -Midad.space1)
        }
    }
}

// MARK: - Previews

@MainActor private func stripSample() -> some View {
    VStack(spacing: Midad.space3) {
        WhyCardStrip(title: "Pronoun", answers: [
            WhyCardStripAnswer(mark: .right, label: ChipLabel(english: "she", arabic: "هِيَ")),
            WhyCardStripAnswer(mark: .missed, label: ChipLabel(english: "you (m)", arabic: "أَنْتَ")),
        ])
        WhyCardStrip(title: "Pronoun", answers: [
            WhyCardStripAnswer(mark: .wrong, label: ChipLabel(english: "he", arabic: "هُوَ")),
            WhyCardStripAnswer(mark: .right, label: ChipLabel(english: "she", arabic: "هِيَ")),
            WhyCardStripAnswer(mark: .right, label: ChipLabel(english: "you (m)", arabic: "أَنْتَ")),
        ])
    }
    .frame(width: 346)
    .padding(Midad.space4)
    .background(Midad.raised)
}

#Preview("WhyCardStrip", traits: .sizeThatFitsLayout) { stripSample() }

#Preview("WhyCardStrip · Night", traits: .sizeThatFitsLayout) { stripSample().preferredColorScheme(.dark) }

#Preview("WhyCardStrip · largest text", traits: .sizeThatFitsLayout) {
    stripSample().environment(\.dynamicTypeSize, .accessibility5)
}
