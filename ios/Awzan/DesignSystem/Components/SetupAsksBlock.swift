// "This setup asks": the count, then a row of the kinds asked and a row of the kinds not asked, each with what it always is.

import SwiftUI

/// What a Practice setup asks, below the cards, in a dashed outline so it doesn't
/// read as a card that opens. The header gives the count; the Asked row ticks each
/// live kind; the Not asked row gives each retired kind with what it always is.
///
///     This setup asks                          ≈ 1,400 words
///     ASKED       ✓ Form   ✓ Tense   ✓ Who the doer can be
///     NOT ASKED   Iʿrāb · muḍāriʿ always marfūʿ   Voice · always maʿrūf
///
/// It takes words only, so the gallery can draw it from made-up ones.
///
/// Used by: PracticeSetupAsksSection; SetupAsksBlockTests.
struct SetupAsksBlock: View {
    /// The rows under the header.
    ///
    ///     asking(asked: ["Form", "Tense"], notAsked: [Iʿrāb · always marfūʿ])
    ///     nothing                                 the header alone: Nothing in scope
    ///
    /// Used by: SetupAsksBlock; PracticeSetupAsksSection, which picks one.
    enum Rows: Equatable {
        case asking(asked: [String], notAsked: [NotAskedChip])
        /// The setup gives no question: no rows.
        case nothing
    }

    /// A kind not asked: its label, then what it always is, or why it has no value.
    ///
    ///     NotAskedChip(label: "Voice", detail: "always maʿrūf")
    ///
    /// Used by: Rows, and SetupAsksBlockChips, which draws it.
    struct NotAskedChip: Hashable {
        let label: String
        let detail: String
    }

    let heading: String
    /// The count's figure, as Practice words it: `≈ 1,400`, `Nothing`.
    let countFigure: String
    /// The count's unit: `words`, `in scope`.
    let countUnit: String
    let askedLabel: String
    let notAskedLabel: String
    let rows: Rows
    /// What VoiceOver reads for the whole block.
    let spokenSummary: String

    var body: some View {
        let shape = RoundedRectangle(cornerRadius: Midad.radiusLg, style: .continuous)
        VStack(alignment: .leading, spacing: Midad.space2) {
            header
            if case .asking(let asked, let notAsked) = rows {
                row(askedLabel) { SetupAsksBlockChips.asked(asked) }
                // No Not asked row when every kind is asked.
                if !notAsked.isEmpty {
                    row(notAskedLabel) { SetupAsksBlockChips.notAsked(notAsked) }
                }
            }
        }
        .padding(.horizontal, Midad.space5)
        .padding(.vertical, Midad.space4)
        .frame(maxWidth: .infinity, alignment: .leading)
        // CHOICE: a dashed outline and no fill, the cards' radius, no chevron.
        .overlay { shape.strokeBorder(Midad.lineStrong, style: StrokeStyle(lineWidth: 1, dash: [4, 3])) }
        .environment(\.layoutDirection, .leftToRight)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(spokenSummary)
    }

    private var header: some View {
        HStack(alignment: .firstTextBaseline, spacing: Midad.space2) {
            Text(heading)
                .typeStyle(.headline)
                .foregroundStyle(Midad.ink)
            Spacer(minLength: Midad.space2)
            // CHOICE: the figure in `headline`; the design's 20pt serif has no type style.
            HStack(alignment: .firstTextBaseline, spacing: Midad.space1) {
                Text(countFigure)
                    .typeStyle(.headline)
                    .foregroundStyle(Midad.ink)
                Text(countUnit)
                    .typeStyle(.body)
                    .foregroundStyle(Midad.inkMuted)
            }
            .lineLimit(1)
            .fixedSize()
        }
    }

    /// A row: its label in a fixed column that never wraps, then its chips.
    private func row(_ label: String, @ViewBuilder chips: () -> some View) -> some View {
        HStack(alignment: .top, spacing: Midad.space2) {
            Text(label.uppercased())
                .typeStyle(.caption)
                .foregroundStyle(Midad.inkFaint)
                .lineLimit(1)
                .frame(width: Self.rowLabelWidth, alignment: .leading)
                // Centred on the first line of chips.
                .padding(.top, 5)
            chips()
        }
    }

    /// The row labels' column, wide enough for "NOT ASKED" on one line.
    static let rowLabelWidth: CGFloat = 84
}

// MARK: - Previews

#Preview("SetupAsksBlock · first open, Paper", traits: .sizeThatFitsLayout) {
    SetupAsksBlockSamples.firstOpen.frame(width: 358).padding(Midad.space4).background(Midad.ground)
}

#Preview("SetupAsksBlock · first open, Night", traits: .sizeThatFitsLayout) {
    SetupAsksBlockSamples.firstOpen.frame(width: 358).padding(Midad.space4).background(Midad.ground)
        .preferredColorScheme(.dark)
}

#Preview("SetupAsksBlock · a long setup that wraps", traits: .sizeThatFitsLayout) {
    SetupAsksBlockSamples.longSetup.frame(width: 358).padding(Midad.space4).background(Midad.ground)
}

#Preview("SetupAsksBlock · nothing in scope, Night", traits: .sizeThatFitsLayout) {
    SetupAsksBlockSamples.nothing.frame(width: 358).padding(Midad.space4).background(Midad.ground)
        .preferredColorScheme(.dark)
}

#Preview("SetupAsksBlock · largest text", traits: .sizeThatFitsLayout) {
    SetupAsksBlockSamples.firstOpen.frame(width: 358).padding(Midad.space4).background(Midad.ground)
        .environment(\.dynamicTypeSize, .accessibility5)
}
