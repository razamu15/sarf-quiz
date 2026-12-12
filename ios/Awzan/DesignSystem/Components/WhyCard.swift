// The card a missed parse row's Explain button opens over the quiz: what was picked against what it is, or the right answers found and missed, and the row's tip.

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
/// the table is up the card is a strip over it, its name and its answers, or is hidden
/// where the two don't fit:
///
///     ┌ Pronoun  ✓ she هِيَ  ＋ you (m) أَنْتَ ┐
///     └──────────────────────────────────┘
///     ┌ the table's panel ───────────────┐
///
/// It fills the space it is given: lay it over the whole quiz.
///
/// Used by: QuizWhySection, over the Quiz screen; the gallery's WhyCardBench.
public struct WhyCard: View {
    private let title: String
    private let contents: WhyCardContents
    private let tip: TipLine?
    private let openTable: AnswerSheetButton?
    private let close: AnswerSheetButton
    private let size: WhyCardSize
    private let measuredStrip: (CGFloat) -> Void

    @ScaledMetric(relativeTo: .body) private var lightbulbSize: CGFloat = 15

    /// - Parameters:
    ///   - title: the row's name: `Voice`.
    ///   - contents: two columns, or the list of right answers.
    ///   - tip: the row's tip; nil draws none.
    ///   - openTable: `See the full table`, over Got it; nil for a row the table doesn't answer.
    ///   - close: `Got it`, and what closing does. A tap on the dimmed quiz does the same.
    ///   - size: the whole card, a strip over the table, or hidden under it.
    ///   - measuredStrip: told the strip's height, before it is ever shown, on a card with `openTable`.
    public init(title: String, contents: WhyCardContents, tip: TipLine?, openTable: AnswerSheetButton? = nil,
                close: AnswerSheetButton, size: WhyCardSize = .full, measuredStrip: @escaping (CGFloat) -> Void = { _ in }) {
        self.title = title
        self.contents = contents
        self.tip = tip
        self.openTable = openTable
        self.close = close
        self.size = size
        self.measuredStrip = measuredStrip
    }

    public var body: some View {
        ZStack {
            // The Full table peek's dimming: see its FUTURE FIX, scrim token.
            Color.black.opacity(0.14)
                .ignoresSafeArea()
                .contentShape(Rectangle())
                .onTapGesture(perform: close.action)
                .accessibilityHidden(true)
            placedCard
        }
        .environment(\.layoutDirection, .leftToRight)
    }

    /// The card in the middle of the screen, or its strip just over the table.
    @ViewBuilder
    private var placedCard: some View {
        let isWhole = !isStrip
        ViewThatFits(in: .vertical) {
            card.padding(.vertical, isWhole ? Midad.space4 : 0)
            ScrollView { card.padding(.vertical, isWhole ? Midad.space4 : 0) }
        }
        .padding(.horizontal, Midad.space4)
        .padding(.bottom, spaceUnderTheStrip)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: isWhole ? .center : .bottom)
        .opacity(size == .hidden ? 0 : 1)
        .accessibilityHidden(size != .full)
    }

    private var isStrip: Bool {
        switch size {
        case .strip:         true
        case .full, .hidden: false
        }
    }

    /// The table's height and the gap over it; 0 for the whole card.
    private var spaceUnderTheStrip: CGFloat {
        switch size {
        case .strip(above: let tableHeight): tableHeight + WhyCardStackRoom.gap
        case .full, .hidden:                 0
        }
    }

    /// The card's surface, holding the whole card or its strip. It is one surface, so it
    /// shrinks and grows between the two.
    private var card: some View {
        let shape = RoundedRectangle(cornerRadius: Midad.radiusLg, style: .continuous)
        return VStack(alignment: .leading, spacing: 0) {
            if isStrip {
                strip.transition(.opacity)
            } else {
                wholeCard.transition(.opacity)
            }
        }
        .background { if openTable != nil { stripCopy } }
        .background(Midad.raised)
        .clipShape(shape)
        .midadShadow(.sheet, in: shape)
        // The text fading in and out moves with the surface, not to where it will end up.
        .geometryGroup()
        .accessibilityElement(children: .contain)
        .accessibilityAddTraits(.isModal)
        .accessibilityAction(.escape, close.action)
    }

    private var strip: some View {
        WhyCardStrip(title: title, answers: contents.stripAnswers)
            .padding(.horizontal, Midad.space4)
            .padding(.vertical, Midad.space1)
    }

    /// The strip at the card's width, never seen, for its height.
    private var stripCopy: some View {
        strip
            .fixedSize(horizontal: false, vertical: true)
            .onGeometryChange(for: CGFloat.self) { $0.size.height } action: { measuredStrip($0) }
            .hidden()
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
        tip: TipLine(rule: "A ḍamma on the prefix means majhūl. Any other vowel means maʿrūf.",
                     arabicExample: ["يُكْتَبُ", "يَكْتُبُ"]),
        close: AnswerSheetButton("Got it") {})
    .background(Midad.ground)
}

#Preview("WhyCard · two words") { whySample(words: true) }

#Preview("WhyCard · no words, Night") { whySample(words: false).preferredColorScheme(.dark) }

#Preview("WhyCard · largest text") { whySample(words: true).environment(\.dynamicTypeSize, .accessibility5) }
