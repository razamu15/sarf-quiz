// What was picked beside what it is: two columns, each with its chips' labels and its word, the letters that differ coloured.

import SwiftUI

/// Two columns side by side: what was picked, in the wrong colours, and what it is,
/// in the right ones. Each has its head, its chips' labels, and its word with the
/// letters that differ from the other word coloured.
///
///     ┌ You picked ────────┐ ┌ It is ─────────────┐
///     │ maʿrūf مَعْرُوف       │ │ majhūl مَجْهُول       │
///     │      يَكْتُبُ         │ │      يُكْتَبُ          │
///     └────────────────────┘ └────────────────────┘
///
/// The columns stack, the picked one first, when they don't fit side by side, as at
/// the accessibility text sizes. With no words, the columns hold the labels alone.
///
/// CHOICE: the picked word's letters are coloured `sign`, the letters that carry the
/// grammar, and the right word's `correct`. `wrong` is a neutral ink in Midād, too
/// close to the rest of the word to mark a letter.
///
/// Used by: WhyCard, under the row's name; the welcome screen's third step.
public struct WhySideBySide: View {
    private let pickedHead: String
    private let picked: [ChipLabel]
    private let rightHead: String
    private let right: [ChipLabel]
    private let words: WhyCardWordPair?

    /// - Parameters:
    ///   - pickedHead, picked: `You picked`, and the chips picked.
    ///   - rightHead, right: `It is`, and the right chips.
    ///   - words: the word the pick would have made and the right word; nil draws none.
    public init(pickedHead: String, picked: [ChipLabel], rightHead: String, right: [ChipLabel],
                words: WhyCardWordPair?) {
        self.pickedHead = pickedHead
        self.picked = picked
        self.rightHead = rightHead
        self.right = right
        self.words = words
    }

    public var body: some View {
        ViewThatFits(in: .horizontal) {
            HStack(alignment: .top, spacing: Midad.space3) { columns }
            VStack(spacing: Midad.space3) { columns }
        }
        .environment(\.layoutDirection, .leftToRight)
    }

    /// What was picked, then what it is.
    @ViewBuilder private var columns: some View {
        column(head: pickedHead, labels: picked, word: words.map { ($0.picked, $0.pickedLetters) },
               ink: Midad.wrong, fill: Midad.wrongSoft, letterInk: Midad.sign)
        column(head: rightHead, labels: right, word: words.map { ($0.right, $0.rightLetters) },
               ink: Midad.correct, fill: Midad.correctSoft, letterInk: Midad.correct)
    }

    private func column(head: String, labels: [ChipLabel], word: (text: String, letters: Set<Int>)?,
                        ink: Color, fill: Color, letterInk: Color) -> some View {
        let shape = RoundedRectangle(cornerRadius: Midad.radiusMd, style: .continuous)
        return VStack(spacing: Midad.space1) {
            // CHOICE: `label` (13/600) in sentence case, as every group label is; the
            // design sets the head in spaced capitals, which Midād never uses.
            Text(head.bidiIsolated)
                .typeStyle(.label)
                .foregroundStyle(Midad.inkMuted)
            ForEach(Array(labels.enumerated()), id: \.offset) { _, label in
                answerLabel(label)
            }
            if let word {
                Text(Self.marked(word.text, letters: word.letters, ink: letterInk))
                    .typeStyle(.arabicDisplay)
                    .foregroundStyle(Midad.ink)
                    // A long word at the largest sizes shrinks rather than break its letters apart.
                    .lineLimit(1)
                    .minimumScaleFactor(0.5)
            }
        }
        .padding(.top, Midad.space3)
        .padding(.horizontal, Midad.space2)
        .padding(.bottom, Midad.space2)
        .frame(maxWidth: .infinity)
        .background(fill, in: shape)
        .overlay(shape.strokeBorder(ink, lineWidth: 1.5))
        .accessibilityElement(children: .combine)
    }

    /// One chip's label: its numeral or English, then its Arabic.
    private func answerLabel(_ label: ChipLabel) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: Midad.space2) {
            if let latin = label.numeral ?? label.english {
                Text(latin.bidiIsolated)
                    .fontWeight(.semibold)
                    .typeStyle(.body)
                    .foregroundStyle(Midad.ink)
            }
            if let arabic = label.arabic {
                Text(arabic.bidiIsolated)
                    .typeStyle(.arabicLabel)
                    .foregroundStyle(Midad.inkMuted)
            }
        }
        .multilineTextAlignment(.center)
    }

    /// A word with some of its letters in `ink` and the rest in the foreground, in one
    /// run of text, so the letters stay joined.
    ///
    ///     يُكْتَبُ, [0, 2]   →   يُ and تَ coloured
    ///
    /// Used by: column, for each word; WhySideBySideTests.
    static func marked(_ word: String, letters: Set<Int>, ink: Color) -> AttributedString {
        var whole = AttributedString()
        for run in SignText.runs(of: word, marking: letters) {
            var piece = AttributedString(run.text)
            if run.isSign { piece.swiftUI.foregroundColor = ink }
            whole += piece
        }
        return whole
    }
}

// MARK: - Previews

@MainActor private func sideBySideSample(words: Bool) -> some View {
    WhySideBySide(
        pickedHead: "You picked", picked: [ChipLabel(english: "manṣūb", arabic: "مَنْصُوب")],
        rightHead: "It is", right: [ChipLabel(english: "marfūʿ", arabic: "مَرْفُوع")],
        words: words ? WhyCardWordPair(picked: "يَكْتُبُوا", pickedLetters: [5], right: "يَكْتُبُونَ", rightLetters: [5]) : nil)
    .padding(Midad.space4)
    .background(Midad.ground)
}

#Preview("WhySideBySide · two words") { sideBySideSample(words: true) }

#Preview("WhySideBySide · no words, Night") { sideBySideSample(words: false).preferredColorScheme(.dark) }

#Preview("WhySideBySide · largest text") {
    sideBySideSample(words: true).environment(\.dynamicTypeSize, .accessibility5)
}
