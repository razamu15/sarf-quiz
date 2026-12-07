// The card a missed parse row's Why? button opens over the quiz: what was picked against what it is, the two words, and the row's tip.

import SwiftUI

/// A card centred over the dimmed quiz, saying why one parse row was missed: the row's
/// name, what was picked beside what it is, the word the pick would have made beside
/// the card's word with the letters that differ coloured, the row's tip, and one button
/// that closes it. A tap on the dimmed quiz closes it too.
///
///     Voice
///     ┌ You picked ────────┐ ┌ It is ─────────────┐
///     │ maʿrūf مَعْرُوف       │ │ majhūl مَجْهُول       │
///     │      يَكْتُبُ         │ │      يُكْتَبُ          │
///     └────────────────────┘ └────────────────────┘
///     💡 A ḍamma on the prefix means majhūl. … يُكْتَبُ · يَكْتُبُ
///     [              Got it              ]
///
/// The two columns stack, the picked one first, when they don't fit side by side, as
/// at the accessibility text sizes; a card taller than the screen scrolls. With no
/// words, the columns hold the labels alone; with no tip, there is no tip line.
///
/// CHOICE: the picked word's letters are coloured `sign`, the letters that carry the
/// grammar, and the right word's `correct`. `wrong` is a neutral ink in Midād, too
/// close to the rest of the word to mark a letter.
///
/// It fills the space it is given: lay it over the whole quiz.
///
/// Used by: QuizWhySection, over the Quiz screen; the gallery's QuizComponentsBench.
public struct WhyCard: View {
    private let title: String
    private let pickedHead: String
    private let picked: [ChipLabel]
    private let rightHead: String
    private let right: [ChipLabel]
    private let words: WhyCardWordPair?
    private let tip: TipLine?
    private let close: AnswerSheetButton

    @ScaledMetric(relativeTo: .body) private var lightbulbSize: CGFloat = 15

    /// - Parameters:
    ///   - title: the row's name: `Voice`.
    ///   - pickedHead, picked: `You picked`, and the chips picked in the row.
    ///   - rightHead, right: `It is`, and the row's right chips.
    ///   - words: the word the pick would have made and the card's word; nil draws none.
    ///   - tip: the row's tip; nil draws none.
    ///   - close: `Got it`, and what closing does. A tap on the dimmed quiz does the same.
    public init(title: String, pickedHead: String, picked: [ChipLabel], rightHead: String, right: [ChipLabel],
                words: WhyCardWordPair?, tip: TipLine?, close: AnswerSheetButton) {
        self.title = title
        self.pickedHead = pickedHead
        self.picked = picked
        self.rightHead = rightHead
        self.right = right
        self.words = words
        self.tip = tip
        self.close = close
    }

    public var body: some View {
        ZStack {
            // The Full table peek's dimming: see its FUTURE FIX, scrim token.
            Color.black.opacity(0.14)
                .ignoresSafeArea()
                .contentShape(Rectangle())
                .onTapGesture(perform: close.action)
                .accessibilityHidden(true)
            ViewThatFits(in: .vertical) {
                card.padding(Midad.space4)
                ScrollView { card.padding(Midad.space4) }
            }
        }
        .environment(\.layoutDirection, .leftToRight)
    }

    private var card: some View {
        let shape = RoundedRectangle(cornerRadius: Midad.radiusLg, style: .continuous)
        return VStack(alignment: .leading, spacing: Midad.space4) {
            Text(title.bidiIsolated)
                .typeStyle(.verdict)
                .foregroundStyle(Midad.ink)
                .accessibilityAddTraits(.isHeader)
            ViewThatFits(in: .horizontal) {
                HStack(alignment: .top, spacing: Midad.space3) { columns }
                VStack(spacing: Midad.space3) { columns }
            }
            if let tip {
                HStack(alignment: .firstTextBaseline, spacing: Midad.space2) {
                    Image(systemName: "lightbulb")
                        .font(.system(size: lightbulbSize))
                        .foregroundStyle(Midad.inkMuted)
                        .accessibilityHidden(true)
                    TipLineText(tip)
                }
            }
            Button(close.label, action: close.action)
                .buttonStyle(.midadPrimary)
        }
        .padding(Midad.space5)
        .background(Midad.raised, in: shape)
        .midadShadow(.sheet, in: shape)
        .accessibilityElement(children: .contain)
        .accessibilityAddTraits(.isModal)
        .accessibilityAction(.escape, close.action)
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
    /// Used by: column, for each word; WhyCardTests.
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

@MainActor private func whySample(words: Bool) -> some View {
    WhyCard(
        title: "Voice",
        pickedHead: "You picked", picked: [ChipLabel(english: "maʿrūf", arabic: "مَعْرُوف")],
        rightHead: "It is", right: [ChipLabel(english: "majhūl", arabic: "مَجْهُول")],
        words: words ? WhyCardWordPair(picked: "يَكْتُبُ", pickedLetters: [0, 2], right: "يُكْتَبُ", rightLetters: [0, 2]) : nil,
        tip: TipLine(rule: "A ḍamma on the prefix means majhūl. Any other vowel means maʿrūf.",
                     arabicExample: ["يُكْتَبُ", "يَكْتُبُ"]),
        close: AnswerSheetButton("Got it") {})
    .background(Midad.ground)
}

#Preview("WhyCard · two words") { whySample(words: true) }

#Preview("WhyCard · no words, Night") { whySample(words: false).preferredColorScheme(.dark) }

#Preview("WhyCard · largest text") { whySample(words: true).environment(\.dynamicTypeSize, .accessibility5) }
