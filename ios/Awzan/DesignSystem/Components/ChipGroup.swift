// A headed row of choosing chips, a sentence saying what to do, and an optional line under them: one group of an open Practice card.

import SwiftUI

/// One group of choices in an open card: its label as a heading, one muted sentence
/// saying what to do, its chips wrapping onto more lines, and an optional muted line
/// under them. Every group in Practice's open cards is one, so their spacing is the
/// same.
///
///     Tense
///     Select the tenses you want to practice.
///     māḍī مَاضٍ   muḍāriʿ مُضَارِع   amr أَمْر
///     Tick muḍāriʿ to choose iʿrāb.
///
///     ChipGroup("Tense", sentence: "Select the tenses you want to practice.",
///               hint: "Tick muḍāriʿ to choose iʿrāb.") {
///         Chip(ChipLabel(english: "māḍī", arabic: "مَاضٍ"), isSelected: true) { … }
///     }
///
/// Used by: ChartScope, for its three axes; Practice's verb-type and form sections;
/// Tables' Compare editor, with no sentence; the gallery's PracticeHomeBench; and
/// ChipGroupTests.
public struct ChipGroup<Chips: View>: View {
    private let label: String
    private let sentence: String?
    private let hint: String?
    private let chips: Chips

    /// - Parameters:
    ///   - sentence: what to do with the chips, under the label; nil draws none.
    ///   - hint: a line under the chips; nil draws none.
    public init(_ label: String, sentence: String?, hint: String?, @ViewBuilder chips: () -> Chips) {
        self.label = label
        self.sentence = sentence
        self.hint = hint
        self.chips = chips()
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: Midad.space3) {
            VStack(alignment: .leading, spacing: 2) {
                // CHOICE: `headline` (17/600) in ink for the label and `body` (15/22) in
                // muted ink for the sentence, not SectionLabel, which other screens share.
                Text(label)
                    .typeStyle(.headline)
                    .foregroundStyle(Midad.ink)
                    .accessibilityAddTraits(.isHeader)
                if let sentence {
                    Text(sentence)
                        .typeStyle(.body)
                        .foregroundStyle(Midad.inkMuted)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
            FlowLayout { chips }
            Hint(hint)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .contain)
    }
}

// MARK: - Previews

#Preview("ChipGroup · with and without a line", traits: .sizeThatFitsLayout) {
    PracticeHomeBench.scopeOfTheMadiAlone.frame(width: 360).padding(Midad.space4).background(Midad.ground)
}
