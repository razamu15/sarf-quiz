// One common mistake as a card: what was said against what it was, how often, a word it was made on, and the tip behind it.

import SwiftUI

/// One of the Stats page's most common mistakes. It takes words only.
///
///     VOICE                          14× of 38 voice mistakes
///     (maʿrūf) → (majhūl)
///     ───────────────────────────────────────────
///     يُنْصَرُ   Form I · muḍāriʿ · هُوَ
///     ┃ A majhūl muḍāriʿ opens on a ḍamma, يُـ.
///
/// Used by: StatsMistakesSection; the gallery's StatsComponentsBench; MistakeCardTests.
public struct MistakeCard: View {
    /// One side of the mistake: English names, or an Arabic word.
    ///
    ///     terms("she and you (m)")    arabic("يَنْصُرُ")
    ///
    /// Used by: MistakeCard.Content.
    public enum Side: Equatable, Sendable {
        case terms(String)
        case arabic(String)

        /// The side's words, whichever kind.
        ///
        /// Used by: the Stats wording, for what a screen reader says.
        public var text: String {
            switch self {
            case .terms(let terms):  return terms
            case .arabic(let word):  return word
            }
        }
    }

    /// A word the mistake was made on, and where it sits in the table.
    ///
    ///     word: "يُنْصَرُ", whereFrom: "Form I · muḍāriʿ · هُوَ"
    ///
    /// Used by: MistakeCard.Content.
    public struct Example: Equatable, Sendable {
        public let word: String
        public let whereFrom: String

        public init(word: String, whereFrom: String) {
            self.word = word
            self.whereFrom = whereFrom
        }
    }

    /// Everything one card says.
    ///
    /// Used by: MistakeCard; the Stats figures, which word it.
    public struct Content: Equatable, Sendable {
        /// The kind of question, as a caps label: `Voice`.
        public let category: String
        /// How often: `14×`.
        public let count: String
        /// Out of how many of its kind: `of 38 voice mistakes`.
        public let share: String
        public let said: Side
        public let was: Side
        /// Nil when the question showed no word, as Write the word doesn't.
        public let example: Example?
        /// Nil when the answer sheet gave no tip for it.
        public let tip: String?
        /// What a screen reader says for the card's top: `Voice: said maʿrūf, was majhūl, 14 times of 38`.
        public let spoken: String

        public init(category: String, count: String, share: String, said: Side, was: Side,
                    example: Example?, tip: String?, spoken: String) {
            self.category = category
            self.count = count
            self.share = share
            self.said = said
            self.was = was
            self.example = example
            self.tip = tip
            self.spoken = spoken
        }
    }

    let content: Content

    public init(_ content: Content) {
        self.content = content
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: Midad.space2) {
            VStack(alignment: .leading, spacing: Midad.space2) {
                HStack(alignment: .firstTextBaseline) {
                    Text(content.category.uppercased())
                        .typeStyle(.caption)
                        .tracking(0.6)
                        .foregroundStyle(Midad.inkFaint)
                    Spacer(minLength: Midad.space2)
                    Text(content.count)
                        .typeStyle(.headline)
                        .foregroundStyle(Midad.ink)
                    Text(content.share)
                        .typeStyle(.caption)
                        .foregroundStyle(Midad.inkMuted)
                }
                FlowLayout(spacing: Midad.space2, lineSpacing: Midad.space1) {
                    MistakeSidePill(side: content.said, isWhatWasSaid: true)
                    Text(verbatim: "→")
                        .typeStyle(.body)
                        .foregroundStyle(Midad.inkFaint)
                    MistakeSidePill(side: content.was, isWhatWasSaid: false)
                }
            }
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(content.spoken)

            if let example = content.example {
                Divider().overlay(Midad.line)
                HStack(alignment: .firstTextBaseline, spacing: Midad.space3) {
                    Text(example.word)
                        .typeStyle(.arabicTitle)
                        .foregroundStyle(Midad.ink)
                        .environment(\.layoutDirection, .rightToLeft)
                    Text(example.whereFrom.leftToRightLine)
                        .typeStyle(.caption)
                        .foregroundStyle(Midad.inkMuted)
                }
                .accessibilityElement(children: .combine)
            }
            if let tip = content.tip {
                // A tip may open on an Arabic word; it is still an English sentence.
                Text(tip.leftToRightLine)
                    .typeStyle(.body)
                    .foregroundStyle(Midad.inkMuted)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.leading, Midad.space3)
                    .overlay(alignment: .leading) {
                        Rectangle().fill(Midad.select).frame(width: 2)
                    }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .statsCardSurface()
    }
}

/// One side of a mistake in its pill: what was said struck through on the sign's
/// tint, what it was on the correct tint. An Arabic word is never struck through.
///
/// Used by: MistakeCard.
struct MistakeSidePill: View {
    let side: MistakeCard.Side
    let isWhatWasSaid: Bool

    var body: some View {
        Group {
            switch side {
            case .terms(let terms):
                Text(terms)
                    .typeStyle(.body)
                    .fontWeight(.semibold)
                    .strikethrough(isWhatWasSaid)
            case .arabic(let word):
                Text(word)
                    .typeStyle(.arabicLabel)
                    .environment(\.layoutDirection, .rightToLeft)
            }
        }
        .foregroundStyle(isWhatWasSaid ? Midad.sign : Midad.correct)
        .padding(.horizontal, Midad.space3)
        .padding(.vertical, 3)
        .background(isWhatWasSaid ? Midad.signSoft : Midad.correctSoft, in: Capsule())
    }
}

// MARK: - Previews

#Preview("MistakeCard", traits: .sizeThatFitsLayout) {
    StatsComponentsBench.mistakesPage.frame(width: 370).padding(Midad.space4).background(Midad.ground)
}

#Preview("MistakeCard · Night", traits: .sizeThatFitsLayout) {
    StatsComponentsBench.mistakesPage.frame(width: 370).padding(Midad.space4).background(Midad.ground)
        .preferredColorScheme(.dark)
}

#Preview("MistakeCard · largest text", traits: .sizeThatFitsLayout) {
    StatsComponentsBench.mistakesPage.frame(width: 370).padding(Midad.space4).background(Midad.ground)
        .environment(\.dynamicTypeSize, .accessibility3)
}
