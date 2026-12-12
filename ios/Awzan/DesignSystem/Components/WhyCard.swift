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
/// The two columns are a WhySideBySide: they stack when they don't fit side by side,
/// hold the labels alone with no words, and say in the picked one why a pick makes no
/// word. A card taller than the screen scrolls;
/// with no tip, there is no tip line.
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
    private let words: WhyCardWords?
    private let tip: TipLine?
    private let close: AnswerSheetButton

    @ScaledMetric(relativeTo: .body) private var lightbulbSize: CGFloat = 15

    /// - Parameters:
    ///   - title: the row's name: `Voice`.
    ///   - pickedHead, picked: `You picked` or `It would be`, and the chips picked in the row.
    ///   - rightHead, right: `It is`, and the row's right chips.
    ///   - words: what the pick makes, or why it makes none, and the card's word; nil draws none.
    ///   - tip: the row's tip; nil draws none.
    ///   - close: `Got it`, and what closing does. A tap on the dimmed quiz does the same.
    public init(title: String, pickedHead: String, picked: [ChipLabel], rightHead: String, right: [ChipLabel],
                words: WhyCardWords?, tip: TipLine?, close: AnswerSheetButton) {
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
            WhySideBySide(pickedHead: pickedHead, picked: picked, rightHead: rightHead, right: right, words: words)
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
}

// MARK: - Previews

@MainActor private func whySample(words: Bool) -> some View {
    WhyCard(
        title: "Voice",
        pickedHead: "You picked", picked: [ChipLabel(english: "maʿrūf", arabic: "مَعْرُوف")],
        rightHead: "It is", right: [ChipLabel(english: "majhūl", arabic: "مَجْهُول")],
        words: words ? WhyCardWords(
            picked: .made(WhyCardWord(particle: nil, word: "يَكْتُبُ", differingLetters: [0, 2])),
            right: WhyCardWord(particle: nil, word: "يُكْتَبُ", differingLetters: [0, 2])) : nil,
        tip: TipLine(rule: "A ḍamma on the prefix means majhūl. Any other vowel means maʿrūf.",
                     arabicExample: ["يُكْتَبُ", "يَكْتُبُ"]),
        close: AnswerSheetButton("Got it") {})
    .background(Midad.ground)
}

#Preview("WhyCard · two words") { whySample(words: true) }

#Preview("WhyCard · no words, Night") { whySample(words: false).preferredColorScheme(.dark) }

#Preview("WhyCard · largest text") { whySample(words: true).environment(\.dynamicTypeSize, .accessibility5) }
