// The card a missed parse row's Explain button opens over the quiz: what was picked against what it is, or the right answers found and missed, and the row's tip.

import SwiftUI

/// A card centred over the dimmed, blurred quiz, saying why one parse row was missed: the row's
/// name, what was picked beside what it is, the word the pick would have made beside
/// the card's word with the letters that differ coloured, the row's tip, and one button
/// that closes it. A tap on the dimmed quiz closes it too.
///
///     Voice
///     ┌ You picked ────────┐ ┌ It is ─────────────┐
///     │ maʿrūf مَعْرُوف       │ │ majhūl مَجْهُول       │
///     │      يَكْتُبُ         │ │      يُكْتَبُ          │
///     └────────────────────┘ └────────────────────┘
///     💡 A ḍamma on the prefix means majhūl. … يُنْصَرُ · يَنْصُرُ
///     [              Got it              ]
///
/// The two columns are a WhySideBySide: they stack when they don't fit side by side,
/// hold the labels alone with no words, and say in the picked one why a pick makes no
/// word. A card taller than the screen scrolls; with no tip, there is no tip line.
///
/// With nothing picked wrong, one list takes the columns' place, under a line that says
/// the picks were right:
///
///     Pronoun
///     Both are right. You found one of the two.
///     ┌ she · you picked this ────── هِيَ تَنْصُرُ ┐
///     └ you (m) · you missed this ╌ أَنْتَ تَنْصُرُ ┘
///
/// A row the full table answers has a second button, over Got it, that opens it. While
/// the table is up the card is hidden under it, and its scrim stays.
///
/// It fills the space it is given: lay it over the whole quiz. The quiz under it blurs
/// itself (see blurredBehindPopUp); the card draws the `scrim` over it.
///
/// Used by: QuizWhySection, over the Quiz screen; ResultsMissPopUp, over Results; the gallery's WhyCardBench.
public struct WhyCard: View {
    private let title: String
    private let contents: WhyCardContents
    private let tip: TipLine?
    private let openTable: AnswerSheetButton?
    private let close: AnswerSheetButton
    private let isUnderTheTable: Bool

    @ScaledMetric(relativeTo: .body) private var lightbulbSize: CGFloat = 15

    /// - Parameters:
    ///   - title: the row's name: `Voice`.
    ///   - contents: two columns, or the list of right answers.
    ///   - tip: the row's tip; nil draws none.
    ///   - openTable: `See the full table`, over Got it; nil for a row the table doesn't answer.
    ///   - close: `Got it`, and what closing does. A tap on the dimmed quiz does the same.
    ///   - isUnderTheTable: whether the table opened from it is up, which hides the card.
    ///     Left out, it is not.
    public init(title: String, contents: WhyCardContents, tip: TipLine?, openTable: AnswerSheetButton? = nil,
                close: AnswerSheetButton, isUnderTheTable: Bool = false) {
        self.title = title
        self.contents = contents
        self.tip = tip
        self.openTable = openTable
        self.close = close
        self.isUnderTheTable = isUnderTheTable
    }

    public var body: some View {
        ZStack {
            Midad.scrim
                .ignoresSafeArea()
                .contentShape(Rectangle())
                .onTapGesture(perform: close.action)
                .accessibilityHidden(true)
            placedCard
        }
        .environment(\.layoutDirection, .leftToRight)
    }

    /// The card in the middle of the screen, scrolling where it is taller than the screen.
    private var placedCard: some View {
        ViewThatFits(in: .vertical) {
            card.padding(.vertical, Midad.space4)
            ScrollView { card.padding(.vertical, Midad.space4) }
        }
        .padding(.horizontal, Midad.space4)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .opacity(isUnderTheTable ? 0 : 1)
        .accessibilityHidden(isUnderTheTable)
    }

    /// The card's surface.
    private var card: some View {
        let shape = RoundedRectangle(cornerRadius: Midad.radiusLg, style: .continuous)
        return wholeCard
            .background(Midad.raised)
            .clipShape(shape)
            .midadShadow(.sheet, in: shape)
            .accessibilityElement(children: .contain)
            .accessibilityAddTraits(.isModal)
            .accessibilityAction(.escape, close.action)
    }

    private var wholeCard: some View {
        VStack(alignment: .leading, spacing: Midad.space4) {
            switch contents {
            case .pickedAgainstRight(let pickedHead, let picked, let rightHead, let right, let words):
                titleText
                WhySideBySide(pickedHead: pickedHead, picked: picked, rightHead: rightHead, right: right, words: words)
            case .rightAnswers(let found, let answers):
                VStack(alignment: .leading, spacing: Midad.space1) {
                    titleText
                    Text(found)
                        .typeStyle(.body)
                        .foregroundStyle(Midad.inkMuted)
                        .fixedSize(horizontal: false, vertical: true)
                }
                WhyRightAnswers(answers)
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
            VStack(spacing: Midad.space2) {
                if let openTable {
                    Button(openTable.label, action: openTable.action)
                        .buttonStyle(.midadSecondary)
                }
                Button(close.label, action: close.action)
                    .buttonStyle(.midadPrimary)
            }
        }
        .padding(Midad.space5)
    }

    private var titleText: some View {
        Text(title.bidiIsolated)
            .typeStyle(.verdict)
            .foregroundStyle(Midad.ink)
            .accessibilityAddTraits(.isHeader)
    }
}

// MARK: - Previews

@MainActor private func whySample(words: Bool) -> some View {
    WhyCard(
        title: "Voice",
        contents: .pickedAgainstRight(
            pickedHead: "You picked", picked: [ChipLabel(english: "maʿrūf", arabic: "مَعْرُوف")],
            rightHead: "It is", right: [ChipLabel(english: "majhūl", arabic: "مَجْهُول")],
            words: words ? WhyCardWords(
                picked: .made(WhyCardWord(particle: nil, word: "يَكْتُبُ", differingLetters: [0, 2])),
                right: WhyCardWord(particle: nil, word: "يُكْتَبُ", differingLetters: [0, 2])) : nil),
        tip: TipLine(rule: "A ḍamma on the prefix means majhūl. A fatḥa means maʿrūf.",
                     arabicExample: ["يُنْصَرُ", "يَنْصُرُ"]),
        close: AnswerSheetButton("Got it") {})
    .background(Midad.ground)
}

#Preview("WhyCard · two words") { whySample(words: true) }

#Preview("WhyCard · no words, Night") { whySample(words: false).preferredColorScheme(.dark) }

#Preview("WhyCard · largest text") { whySample(words: true).environment(\.dynamicTypeSize, .accessibility5) }
