// A headed row of choosing chips, a sentence saying what to do, and an optional line under them: one group of an open Practice card.

import SwiftUI

/// One group of choices in an open card: its label as a heading, one muted sentence
/// saying what to do, its chips wrapping onto more lines, and an optional muted line
/// under them. Every group in Practice's open cards is one, so their spacing is the
/// same.
///
///     Voice
///     Select which voices you want.
///     maʿrūf مَعْرُوف   majhūl مَجْهُول
///
///     ChipGroup("Voice", sentence: "Select which voices you want.", hint: nil) {
///         Chip(ChipLabel(english: "maʿrūf", arabic: "مَعْرُوف"), isSelected: true) { … }
///     }
///
/// Used by: ChartScope, for its three axes; Practice's verb-type and form sections;
/// Tables' Compare editor, with no sentence; the gallery's PracticeHomeBench; and
/// ChipGroupTests.
public struct ChipGroup<Chips: View>: View {
    private let label: String
    private let sentence: String?
    private let sentenceKeptRoomFor: String?
    private let hint: String?
    private let chips: Chips

    // FUTURE FIX, ChipGroup hint: no group passes a hint now that an axis's reason takes
    // the sentence's place. Dropping the parameter touches Tables' Compare editor.
    /// - Parameters:
    ///   - sentence: what to do with the chips, under the label; nil draws none.
    ///   - keepingRoomFor: another sentence the group swaps this one for; the group is
    ///     as tall as the taller of the two, so a swap moves nothing under it. nil keeps
    ///     room for none.
    ///   - hint: a line under the chips; nil draws none.
    public init(_ label: String, sentence: String?, keepingRoomFor otherSentence: String? = nil, hint: String?,
                @ViewBuilder chips: () -> Chips) {
        self.label = label
        self.sentence = sentence
        self.sentenceKeptRoomFor = otherSentence
        self.hint = hint
        self.chips = chips()
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: Midad.space3) {
            VStack(alignment: .leading, spacing: 2) {
                // CHOICE: `headline` (17/600) in ink for the label and `caption` (12/500) in
                // muted ink for the sentence, a step under the label, as the owner asked; not
                // SectionLabel, which other screens share.
                Text(label)
                    .typeStyle(.headline)
                    .foregroundStyle(Midad.ink)
                    .accessibilityAddTraits(.isHeader)
                if let sentence {
                    // The other sentence is laid out unseen, so the taller of the two sets the height.
                    ZStack(alignment: .topLeading) {
                        sentenceText(sentence)
                        if let sentenceKeptRoomFor {
                            sentenceText(sentenceKeptRoomFor)
                                .hidden()
                                .accessibilityHidden(true)
                        }
                    }
                }
            }
            FlowLayout { chips }
            Hint(hint)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .contain)
    }

    private func sentenceText(_ text: String) -> some View {
        Text(text)
            .typeStyle(.caption)
            .foregroundStyle(Midad.inkMuted)
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, alignment: .leading)
    }
}

// MARK: - Previews

#Preview("ChipGroup · with and without a line", traits: .sizeThatFitsLayout) {
    PracticeHomeBench.scopeOfTheMadiAlone.frame(width: 360).padding(Midad.space4).background(Midad.ground)
}
