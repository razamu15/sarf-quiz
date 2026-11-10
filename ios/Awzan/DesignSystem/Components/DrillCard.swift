// The card for one drill: what it is, how long, what it asks, and the button that starts it.

import SwiftUI

/// One drill in front: a kicker, the drill's name in the serif with its Arabic beside
/// it, one line saying what it holds, two pills (its length and its quiz type), and a
/// full-width Start.
///
///     DrillCard(kicker: "Start here", title: "Sound verbs", arabic: "سَالِم",
///               description: "No weak letters — the foundation.",
///               length: "5 words", quizType: "Parse the word",
///               startLabel: "Start", startDisabledReason: nil) { … }
///
/// Used by: HomeHeroSection (Home's drill in front), the gallery's
/// PracticeHomeBench, and DrillCardTests.
public struct DrillCard: View {
    private let kicker: String
    private let title: String
    private let arabic: String
    private let description: String
    private let length: String
    private let quizType: String
    private let startLabel: String
    private let startDisabledReason: String?
    private let start: () -> Void

    /// - Parameters:
    ///   - kicker: the line above the title: `Pick up where you left off`.
    ///   - title: the drill's name: `Weak verbs`.
    ///   - arabic: its Arabic name: `مُعْتَلّ`.
    ///   - description: one line saying what it holds.
    ///   - length: the first pill: `5 words`.
    ///   - quizType: the second pill: `Parse the word`.
    ///   - startLabel: the button's label: `Start`.
    ///   - startDisabledReason: why the drill cannot start, printed under the button,
    ///     which is then disabled; nil when it can start.
    // CHOICE: the two pills are named for what they say, not a list, so the length
    // always comes first. The reason has no default, so a caller says nil.
    public init(
        kicker: String,
        title: String,
        arabic: String,
        description: String,
        length: String,
        quizType: String,
        startLabel: String,
        startDisabledReason: String?,
        start: @escaping () -> Void
    ) {
        self.kicker = kicker
        self.title = title
        self.arabic = arabic
        self.description = description
        self.length = length
        self.quizType = quizType
        self.startLabel = startLabel
        self.startDisabledReason = startDisabledReason
        self.start = start
    }

    public var body: some View {
        let shape = RoundedRectangle(cornerRadius: Midad.radiusLg, style: .continuous)
        VStack(alignment: .leading, spacing: Midad.space2) {
            Text(kicker.bidiIsolated)
                .typeStyle(.label)
                .foregroundStyle(Midad.inkMuted)
            HStack(alignment: .firstTextBaseline, spacing: Midad.space2) {
                Text(title.bidiIsolated)
                    // CHOICE: `screenTitle` (30/36), the serif at 500; the design sets the
                    // card's title at 26/32, which no style holds.
                    .typeStyle(.screenTitle)
                    .foregroundStyle(Midad.ink)
                Text(arabic.bidiIsolated)
                    // CHOICE: `arabicTitle` (28/50); the design's line is 40.
                    .typeStyle(.arabicTitle)
                    .foregroundStyle(Midad.inkMuted)
            }
            .accessibilityElement(children: .combine)
            .accessibilityAddTraits(.isHeader)
            Text(description.bidiIsolated)
                .typeStyle(.body)
                .foregroundStyle(Midad.inkMuted)
            // CHOICE: the design's own numbers: pills 6pt apart, 4pt more above them
            // and 8pt more below.
            FlowLayout(spacing: 6, lineSpacing: 6) {
                Pill(length)
                Pill(quizType)
            }
            .padding(.top, Midad.space1)
            .padding(.bottom, Midad.space2)
            Button(startLabel, action: start)
                .buttonStyle(.midadPrimary)
                .disabled(startDisabledReason != nil)
            if let startDisabledReason {
                Hint(startDisabledReason)
            }
        }
        .padding(Midad.space5)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Midad.raised, in: shape)
        .overlay(shape.strokeBorder(Midad.line, lineWidth: 1))
        .midadShadow(.raised, in: shape)
        // Each line runs left to right; the title's Arabic follows the English.
        .environment(\.layoutDirection, .leftToRight)
        .accessibilityElement(children: .contain)
    }
}

// MARK: - Previews

#Preview("DrillCard · ready", traits: .sizeThatFitsLayout) {
    PracticeHomeBench.weakVerbsDrill.frame(width: 360).padding(Midad.space4).background(Midad.ground)
}

#Preview("DrillCard · cannot start", traits: .sizeThatFitsLayout) {
    PracticeHomeBench.drillThatCannotStart.frame(width: 360).padding(Midad.space4).background(Midad.ground)
}

#Preview("DrillCard · Night", traits: .sizeThatFitsLayout) {
    PracticeHomeBench.weakVerbsDrill.frame(width: 360).padding(Midad.space4).background(Midad.ground)
        .preferredColorScheme(.dark)
}

#Preview("DrillCard · largest text", traits: .sizeThatFitsLayout) {
    PracticeHomeBench.weakVerbsDrill.frame(width: 360).padding(Midad.space4).background(Midad.ground)
        .environment(\.dynamicTypeSize, .accessibility5)
}
