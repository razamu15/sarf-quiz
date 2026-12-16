// What a Practice setup asks: a row of the kinds asked and a row of the kinds not asked, each with what it always is.

import SwiftUI

/// The rows of what a Practice setup asks. The Asked row ticks each live kind; the Not
/// asked row gives each retired kind with what it always is. A setup that gives no
/// question says why, then what is picked on each card.
///
///     ASKED       ✓ Form   ✓ Tense   ✓ Pronoun
///     NOT ASKED   Iʿrāb · muḍāriʿ always marfūʿ   Voice · always maʿrūf
///
///     You can't start this quiz yet: no tense is selected. …
///     QUESTION    Break down the word
///     VERBS       Sound · Forms I, II, X
///     CHARTS      No tense ticked
///
/// It takes words only, so the gallery can draw it from made-up ones.
///
/// Used by: PracticeSetupAsksSheet; SetupAsksBlockTests.
struct SetupAsksBlock: View {
    /// The rows.
    ///
    ///     asking(asked: ["Form", "Tense"], notAsked: [Iʿrāb · always marfūʿ])
    ///     cannotStart(why: "You can't start …", picks: [Question · Break down the word, …])
    ///
    /// Used by: SetupAsksBlock; PracticeSetupAsksSheet, which picks one.
    enum Rows: Equatable {
        case asking(asked: [String], notAsked: [NotAskedChip])
        /// The setup gives no question: why, in a sentence, and what each card has picked.
        case cannotStart(why: String, picks: [PicksRow])
    }

    /// One card's picks, under its short name.
    ///
    ///     PicksRow(label: "Verbs", pills: [Sound سَالِم, Forms I, II, X])
    ///
    /// Used by: Rows.cannotStart, and the block, which draws it as a row.
    struct PicksRow: Equatable {
        let label: String
        let pills: [PillLabel]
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

    let askedLabel: String
    let notAskedLabel: String
    let rows: Rows

    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    var body: some View {
        VStack(alignment: .leading, spacing: Midad.space2) {
            switch rows {
            case .asking(let asked, let notAsked):
                row(askedLabel) { SetupAsksBlockChips.asked(asked) }
                // No Not asked row when every kind is asked.
                if !notAsked.isEmpty {
                    row(notAskedLabel) { SetupAsksBlockChips.notAsked(notAsked) }
                }
            case .cannotStart(let why, let picks):
                Text(why)
                    .typeStyle(.body)
                    .foregroundStyle(Midad.ink)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.bottom, Midad.space2)
                ForEach(picks, id: \.label) { picksRow in
                    row(picksRow.label) {
                        FlowLayout(spacing: 6, lineSpacing: 6) {
                            ForEach(Array(picksRow.pills.enumerated()), id: \.offset) { _, pill in Pill(pill) }
                        }
                    }
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .environment(\.layoutDirection, .leftToRight)
    }

    /// A row: its label in a fixed column that never wraps, then its chips. At
    /// accessibility text sizes the label sits on its own line above the chips instead.
    private func row(_ label: String, @ViewBuilder chips: () -> some View) -> some View {
        let caption = Text(label.uppercased())
            .typeStyle(.caption)
            .foregroundStyle(Midad.inkFaint)
        return Group {
            if dynamicTypeSize.isAccessibilitySize {
                VStack(alignment: .leading, spacing: Midad.space1) {
                    caption
                    chips()
                }
            } else {
                HStack(alignment: .top, spacing: Midad.space2) {
                    caption
                        .lineLimit(1)
                        .frame(width: Self.rowLabelWidth, alignment: .leading)
                        // Centred on the first line of chips.
                        .padding(.top, 5)
                    chips()
                }
            }
        }
    }

    /// The row labels' column at ordinary text sizes, wide enough for "NOT ASKED" on one line.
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
