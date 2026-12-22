// One topic as a card: its name, its Arabic term and its first words, with a tick, an Add button or neither.

import SwiftUI

/// A topic a student may have covered, known by its name or by its words.
///
///     [✓] The past                 māḍī مَاضٍ
///            كَتَبُوا   كَتَبَا   كَتَبَ
///
///     TopicCard("The past", termLatin: "māḍī", termArabic: "مَاضٍ",
///               words: ["كَتَبَ", "كَتَبَا", "كَتَبُوا"],
///               accessory: .tick(isTicked: true) { … })
///
/// Used by: the beginner's coverage list (StartingPointFirstTables); NotCoveredYetCard; the gallery's
/// CoverageComponentsBench; TopicCardTests.
public struct TopicCard: View {
    private let name: String
    private let termLatin: String?
    private let termArabic: String?
    private let words: [String]
    private let accessory: TopicCardAccessory?

    /// - Parameters:
    ///   - termLatin: the term in Latin letters, `māḍī`; nil draws none.
    ///   - termArabic: the term in Arabic, `مَاضٍ`; nil draws none.
    ///   - words: the topic's first words, first word first; empty draws no row.
    ///   - accessory: nil for a card that is only read.
    public init(
        _ name: String,
        termLatin: String?,
        termArabic: String?,
        words: [String],
        accessory: TopicCardAccessory?
    ) {
        self.name = name
        self.termLatin = termLatin
        self.termArabic = termArabic
        self.words = words
        self.accessory = accessory
    }

    public var body: some View {
        switch accessory {
        case .tick(let isTicked, let toggle):
            Button(action: toggle) { face(isTicked: isTicked) }
                .buttonStyle(.plain)
                .accessibilityAddTraits(isTicked ? [.isToggle, .isSelected] : .isToggle)
        case .add:
            face(isTicked: false).accessibilityElement(children: .contain)
        case nil:
            face(isTicked: false).accessibilityElement(children: .combine)
        }
    }

    private func face(isTicked: Bool) -> some View {
        VStack(spacing: Midad.space2) {
            // The term goes under a long name, and at the largest text sizes Add goes under both.
            ViewThatFits(in: .horizontal) {
                HStack(spacing: Midad.space3) {
                    tickBox
                    nameText
                    Spacer(minLength: 0)
                    term
                    addButton
                }
                HStack(spacing: Midad.space3) {
                    tickBox
                    nameOverTerm
                    addButton
                }
                VStack(alignment: .leading, spacing: Midad.space2) {
                    HStack(spacing: Midad.space3) {
                        tickBox
                        nameOverTerm
                    }
                    addButton
                }
            }
            if !words.isEmpty {
                ExampleWordsRow(words, look: isTicked ? .boxesOnTint : .boxes)
                    .frame(maxWidth: .infinity)
            }
        }
        .padding(Midad.space4)
        .outlinedCardSurface(isPicked: isTicked)
        .environment(\.layoutDirection, .leftToRight)
    }

    private var nameText: some View {
        Text(name.bidiIsolated)
            .typeStyle(.headline)
            .foregroundStyle(Midad.ink)
            .multilineTextAlignment(.leading)
    }

    private var nameOverTerm: some View {
        VStack(alignment: .leading, spacing: 0) {
            nameText
            term
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    @ViewBuilder private var term: some View {
        if termLatin != nil || termArabic != nil {
            // The Arabic goes under the Latin when the two do not fit on one line.
            ViewThatFits(in: .horizontal) {
                HStack(spacing: Midad.space1) { termHalves }
                VStack(alignment: .leading, spacing: 0) { termHalves }
            }
            .foregroundStyle(Midad.inkMuted)
        }
    }

    @ViewBuilder private var termHalves: some View {
        if let termLatin {
            Text(termLatin.bidiIsolated)
                .typeStyle(.caption)
                .multilineTextAlignment(.leading)
        }
        if let termArabic {
            Text(termArabic.bidiIsolated).typeStyle(.arabicLabel).fixedSize()
        }
    }

    @ViewBuilder private var tickBox: some View {
        if case .tick(let isTicked, _) = accessory {
            TickBox(isTicked: isTicked, surface: .option)
        }
    }

    // CHOICE: the outlined small button, not a gold one, because a screen has one gold
    // button and a list may show several of these.
    @ViewBuilder private var addButton: some View {
        if case .add(let label, let action) = accessory {
            Button(label, action: action)
                .buttonStyle(.midadSmall)
                .fixedSize()
                // Several cards may each have an Add, so a screen reader hears which.
                .accessibilityLabel("\(label), \(name)")
        }
    }
}

// MARK: - Previews

#Preview("TopicCard", traits: .sizeThatFitsLayout) {
    CoverageComponentsBench.topicCards.frame(width: 360).padding(Midad.space4).background(Midad.ground)
}

#Preview("TopicCard · Night", traits: .sizeThatFitsLayout) {
    CoverageComponentsBench.topicCards.frame(width: 360).padding(Midad.space4).background(Midad.ground)
        .preferredColorScheme(.dark)
}

#Preview("TopicCard · largest text", traits: .sizeThatFitsLayout) {
    CoverageComponentsBench.topicCards.frame(width: 360).padding(Midad.space4).background(Midad.ground)
        .environment(\.dynamicTypeSize, .accessibility5)
}
