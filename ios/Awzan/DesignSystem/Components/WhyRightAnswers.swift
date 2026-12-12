// The right answers of a row that takes several, one under the other: each with its name, whether it was picked, and the word where it belongs.

import SwiftUI

/// A list of right answers. One that was picked is filled in the right colour; one that
/// was missed is dashed and unfilled, as a missed chip is on the card behind.
///
///     ┌ marfūʿ ────────────────────┐
///     │ ✓ you picked this    أَنْتِ تُحَاجَيْنَ │
///     └────────────────────────────┘
///     ┌ mabnī ╌╌╌╌╌╌╌╌╌╌╌╌╌╌╌╌╌╌╌╌╌┐
///     ╎ ＋ you missed this   أَنْتُنَّ تُحَاجَيْنَ ╎
///     └╌╌╌╌╌╌╌╌╌╌╌╌╌╌╌╌╌╌╌╌╌╌╌╌╌╌╌╌┘
///
/// What is read before a word is coloured `sign`. In a list where one answer's word
/// doesn't fit beside its name, as at the accessibility text sizes, every word goes
/// under its name.
///
/// Used by: WhyCard, for a row with nothing picked wrong; the gallery's WhyCardBench.
public struct WhyRightAnswers: View {
    private let answers: [WhyCardRightAnswer]

    @ScaledMetric(relativeTo: .caption) private var markSize: CGFloat = 10
    /// The width a name and its status ask for, so a word that would squeeze them goes
    /// under them.
    @ScaledMetric(relativeTo: .caption) private var nameWidth: CGFloat = 104

    public init(_ answers: [WhyCardRightAnswer]) {
        self.answers = answers
    }

    public var body: some View {
        ViewThatFits(in: .horizontal) {
            list(wordsUnderNames: false)
            list(wordsUnderNames: true)
        }
        .environment(\.layoutDirection, .leftToRight)
    }

    private func list(wordsUnderNames: Bool) -> some View {
        VStack(spacing: Midad.space2) {
            ForEach(Array(answers.enumerated()), id: \.offset) { _, answer in
                box(answer, wordUnderName: wordsUnderNames)
            }
        }
    }

    /// One answer in its box.
    private func box(_ answer: WhyCardRightAnswer, wordUnderName: Bool) -> some View {
        // CHOICE: the fill and the border are the graded chip's own, so an answer reads here
        // as it does on the card behind.
        let state = AnswerState.graded(isPicked: answer.isPicked, isRight: true)
        let shape = RoundedRectangle(cornerRadius: Midad.radiusMd, style: .continuous)
        return VStack(alignment: .leading, spacing: 0) {
            if wordUnderName {
                nameAndStatus(answer)
                wordText(answer)
                    // A long word at the largest sizes shrinks rather than break its letters apart.
                    .minimumScaleFactor(0.4)
                    .frame(maxWidth: .infinity, alignment: .trailing)
            } else {
                HStack(spacing: Midad.space2) {
                    nameAndStatus(answer)
                        .frame(idealWidth: nameWidth, maxWidth: .infinity, alignment: .leading)
                    wordText(answer)
                        .fixedSize()
                }
            }
            if let meaning = answer.meaning {
                Text(meaning.bidiIsolated)
                    .typeStyle(.caption)
                    .foregroundStyle(Midad.inkMuted)
                    .fixedSize(horizontal: false, vertical: true)
                    .frame(idealWidth: nameWidth, maxWidth: .infinity, alignment: .trailing)
                    .multilineTextAlignment(.trailing)
            }
        }
        .padding(.horizontal, Midad.space3)
        .padding(.vertical, Midad.space2)
        .background(state.fill(on: .chip), in: shape)
        .overlay(shape.strokeBorder(state.borderColor, style: state.borderStyle))
        .accessibilityElement(children: .combine)
    }

    /// The answer's name over whether it was picked.
    private func nameAndStatus(_ answer: WhyCardRightAnswer) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(answer.name.bidiIsolated)
                .fontWeight(.semibold)
                .typeStyle(.body)
                .foregroundStyle(Midad.ink)
            HStack(alignment: .firstTextBaseline, spacing: Midad.space1) {
                Image(systemName: answer.isPicked ? VerdictMark.tick.symbolName : "plus")
                    .font(.system(size: markSize, weight: .bold))
                    // The words beside it say the same.
                    .accessibilityHidden(true)
                Text(answer.status.bidiIsolated)
                    .typeStyle(.caption)
            }
            .foregroundStyle(Midad.correct)
        }
        .fixedSize(horizontal: false, vertical: true)
    }

    private func wordText(_ answer: WhyCardRightAnswer) -> some View {
        Text(Self.withItsLead(answer))
            .typeStyle(.arabicTitle)
            .foregroundStyle(Midad.ink)
            .lineLimit(1)
    }

    /// The word with what is read before it in `sign`, as one run of text, which reads
    /// right to left.
    ///
    ///     أَنْتِ لَنْ, تُسَامِي   →   أَنْتِ لَنْ تُسَامِي, its first two words coloured
    ///
    /// Used by: wordText; WhyRightAnswersTests.
    static func withItsLead(_ answer: WhyCardRightAnswer) -> AttributedString {
        guard let lead = answer.lead else { return AttributedString(answer.word) }
        var coloured = AttributedString(lead)
        coloured.swiftUI.foregroundColor = Midad.sign
        return coloured + AttributedString(" " + answer.word)
    }
}

// MARK: - Previews

@MainActor private func rightAnswersSample() -> some View {
    WhyRightAnswers([
        WhyCardRightAnswer(name: "marfūʿ", isPicked: true, status: "you picked this", pronoun: "أَنْتِ",
                           particle: nil, word: "تُحَاجَيْنَ", meaning: nil),
        WhyCardRightAnswer(name: "mabnī — no iʿrāb", isPicked: false, status: "you missed this", pronoun: "أَنْتُنَّ",
                           particle: nil, word: "تُحَاجَيْنَ", meaning: nil),
    ])
    .padding(Midad.space4)
    .background(Midad.ground)
}

#Preview("WhyRightAnswers") { rightAnswersSample() }

#Preview("WhyRightAnswers · Night") { rightAnswersSample().preferredColorScheme(.dark) }

#Preview("WhyRightAnswers · largest text") {
    rightAnswersSample().environment(\.dynamicTypeSize, .accessibility5)
}
