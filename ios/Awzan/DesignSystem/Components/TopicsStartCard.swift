// The card that starts one quiz on named topics: its title, one line, a pill per topic, example words, a note, Start and a line that leads on.

import SwiftUI

/// A raised card with a title in the serif, one line under it, the topics the quiz asks
/// as pills, a few example words, a note, and a full-width Start. It is DrillCard's shape
/// with nothing to pick.
///
///     TopicsStartCard(title: "Quick practice", description: "The table you’ve covered.",
///                     topics: ["The past"], words: ["كَتَبَ", "كَتَبَا", "كَتَبُوا"], note: nil,
///                     startLabel: "Start", startDisabledReason: nil, foot: nil) { … }
///
/// Used by: HomeCoveredPracticeSection (Home's Quick practice on what is covered), the
/// gallery's TopicsStartCardBench, and TopicsStartCardTests.
public struct TopicsStartCard: View {
    private let title: String
    private let description: String
    private let topics: [String]
    private let words: [String]
    private let note: String?
    private let startLabel: String
    private let startDisabledReason: String?
    private let foot: CardFootLink?
    private let start: () -> Void

    /// - Parameters:
    ///   - title: the card's name: `Quick practice`.
    ///   - description: one line saying what the quiz is drawn from.
    ///   - topics: a pill each, in order; empty draws none.
    ///   - words: example words, first word first; empty draws none.
    ///   - note: a line under the pills: `Sound and doubled verbs.`; nil draws none.
    ///   - startLabel: the button's label: `Start`.
    ///   - startDisabledReason: why it cannot start, printed under the button, which is
    ///     then disabled; nil when it can start.
    ///   - foot: a line under Start that leads somewhere; nil draws none.
    public init(
        title: String,
        description: String,
        topics: [String],
        words: [String],
        note: String?,
        startLabel: String,
        startDisabledReason: String?,
        foot: CardFootLink?,
        start: @escaping () -> Void
    ) {
        self.title = title
        self.description = description
        self.topics = topics
        self.words = words
        self.note = note
        self.startLabel = startLabel
        self.startDisabledReason = startDisabledReason
        self.foot = foot
        self.start = start
    }

    public var body: some View {
        let shape = RoundedRectangle(cornerRadius: Midad.radiusLg, style: .continuous)
        VStack(alignment: .leading, spacing: Midad.space2) {
            // CHOICE: the title and the line are set as DrillCard's, so Home's card keeps its
            // look when the student has covered everything and the drills take its place.
            Text(title.bidiIsolated)
                .typeStyle(.screenTitle)
                .foregroundStyle(Midad.ink)
                .accessibilityAddTraits(.isHeader)
            Text(description.bidiIsolated)
                .typeStyle(.body)
                .foregroundStyle(Midad.inkMuted)
            if !topics.isEmpty {
                FlowLayout(spacing: Midad.space2, lineSpacing: Midad.space2) {
                    ForEach(topics, id: \.self) { Pill($0) }
                }
                .padding(.top, Midad.space1)
            }
            if !words.isEmpty {
                ExampleWordsRow(words, look: .boxes)
                    .frame(maxWidth: .infinity)
                    .padding(.top, Midad.space1)
            }
            if let note {
                Text(note.bidiIsolated)
                    .typeStyle(.body)
                    .foregroundStyle(Midad.inkMuted)
                    .fixedSize(horizontal: false, vertical: true)
            }
            Button(startLabel, action: start)
                .buttonStyle(.midadPrimary)
                .disabled(startDisabledReason != nil)
                .padding(.top, Midad.space2)
            if let startDisabledReason {
                Hint(startDisabledReason)
            }
            foot
        }
        .padding([.horizontal, .top], Midad.space5)
        // The foot line's own height holds space under its words.
        .padding(.bottom, foot == nil ? Midad.space5 : Midad.space2)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Midad.raised, in: shape)
        .overlay(shape.strokeBorder(Midad.line, lineWidth: 1))
        .midadShadow(.raised, in: shape)
        .environment(\.layoutDirection, .leftToRight)
        .accessibilityElement(children: .contain)
    }
}

// MARK: - Previews

#Preview("TopicsStartCard", traits: .sizeThatFitsLayout) {
    TopicsStartCardBench.page.frame(width: 360).padding(Midad.space4).background(Midad.ground)
}

#Preview("TopicsStartCard · Night", traits: .sizeThatFitsLayout) {
    TopicsStartCardBench.page.frame(width: 360).padding(Midad.space4).background(Midad.ground)
        .preferredColorScheme(.dark)
}

#Preview("TopicsStartCard · largest text", traits: .sizeThatFitsLayout) {
    TopicsStartCardBench.page.frame(width: 360).padding(Midad.space4).background(Midad.ground)
        .environment(\.dynamicTypeSize, .accessibility5)
}
