// The chip: a bilingual button in a wrapping row, for choosing from a set where
// every option stays visible, or for answering one row of a parse card.
//
// Used by: Tables' form chips, the parse card's rows and Practice's chart scope.

import SwiftUI

/// What a chip says: a form numeral, an English word and an Arabic word, all
/// optional, and a note for a word that needs one. They are kept as separate parts
/// so each can be isolated from the others (see BidiText).
///
/// Used by: Chip and ChartScopeChip, which take one; QuizModel.ShownChip,
/// for the parse card's chips; Tables' FormChipsSection; Practice's PracticeChip
/// and the sections that make its chips; WhySideBySide, for the Explain card's labels.
public struct ChipLabel: Equatable, Sendable {
    /// The form numeral: `I`, `VIII`.
    public let numeral: String?
    /// The English word: `Hollow`, `Past`.
    public let english: String?
    /// The Arabic word: `فَعَّلَ`, `مَاضٍ`.
    public let arabic: String?
    /// What the English means, said beside it: `no iʿrāb` for mabnī. Nil for a word
    /// that says enough alone.
    public let note: String?

    public init(numeral: String? = nil, english: String? = nil, arabic: String? = nil, note: String? = nil) {
        self.numeral = numeral
        self.english = english
        self.arabic = arabic
        self.note = note
    }
}

/// One chip. It only reports taps; whoever owns the set holds the selection, and
/// whoever owns the question works out each answer's state.
///
///     Chip(ChipLabel(numeral: "II", arabic: "فَعَّلَ"), isSelected: false) { … }
///     Chip(ChipLabel(english: "she", arabic: "هِيَ"), answer: .picked, picking: .many) { … }
///
/// Its slots always run numeral, English, Arabic, left to right; an answer adds a
/// tick box before them and its verdict after them.
///
/// Used by: Tables' FormChipsSection, QuizParseAnswers, ChartScope, the gallery's
/// benches, and ChipTests.
public struct Chip: View {
    private let label: ChipLabel
    private let role: ChipRole
    private let action: () -> Void

    // CHOICE: the mark is 13pt, sized by eye to the chip's smaller box.
    @ScaledMetric(relativeTo: .footnote) private var markSize: CGFloat = 13

    /// A chip for choosing from a set: Tables' forms.
    ///
    /// - Parameter isEnabled: false for a value the set lacks, drawn dashed and faint.
    public init(
        _ label: ChipLabel,
        isSelected: Bool,
        isEnabled: Bool = true,
        action: @escaping () -> Void
    ) {
        self.label = label
        self.role = .choosing(isSelected: isSelected, isEnabled: isEnabled)
        self.action = action
    }

    /// A chip that answers a question: one chip of a parse row, in one of the six
    /// answer states. Once graded it takes no taps.
    ///
    /// - Parameter picking: `many` draws a tick box before any tap.
    public init(
        _ label: ChipLabel,
        answer state: AnswerState,
        picking: AnswerPicking,
        action: @escaping () -> Void
    ) {
        self.label = label
        self.role = .answering(state, picking: picking)
        self.action = action
    }

    public var body: some View {
        Group {
            if role.isButton {
                Button(action: action) { face }
                    .buttonStyle(.plain)
                    .disabled(!role.isEnabled)
            } else {
                // A graded chip reads as one element: its label, then its verdict.
                face.accessibilityElement(children: .combine)
            }
        }
        .accessibilityAddTraits(role.accessibilityTraits)
        .answerCrossFade(role.answerState)
    }

    private var face: some View {
        let shape = RoundedRectangle(cornerRadius: Midad.radiusSm, style: .continuous)
        return HStack(spacing: Midad.space2) {
            if role.showsTickBox {
                TickBox(isTicked: role.isTicked, surface: .chip)
            }
            if let numeral = label.numeral {
                Text(numeral.bidiIsolated)
                    .typeStyle(.label)
                    .monospacedDigit()
                    .strikethrough(role.strikesEnglish)
            }
            if let english = label.english {
                // CHOICE: a chip keeps its note on its one line after a dash,
                // `mabnī — no iʿrāb`, so the row of chips stays one height.
                Text((label.note.map { "\(english) — \($0)" } ?? english).bidiIsolated)
                    .typeStyle(.label)
                    .strikethrough(role.strikesEnglish)
            }
            if let arabic = label.arabic {
                Text(arabic.bidiIsolated)
                    .typeStyle(.arabicLabel)
                    .foregroundStyle(role.arabicInk)
            }
            if let mark = role.mark {
                if let verdictText = role.verdictText {
                    // CHOICE: `caption` (12/500), the nearest style; the design sets the
                    // word at 11/600, which no type style holds.
                    Text(verdictText.bidiIsolated)
                        .typeStyle(.caption)
                        .foregroundStyle(mark.color)
                }
                mark.image(size: markSize)
            }
        }
        .padding(.horizontal, Midad.space3)
        // CHOICE: 40pt in both roles, the design's chip. An answer chip is a quiz
        // control, and the quiz asks 44pt of those.
        .frame(minHeight: 40)
        .background(role.fill)
        .foregroundStyle(role.englishInk)
        .overlay(shape.strokeBorder(role.borderColor, style: role.borderStyle))
        .clipShape(shape)
        // The slots always run numeral, English, Arabic, left to right.
        .environment(\.layoutDirection, .leftToRight)
    }
}

// MARK: - Previews

#Preview("Chips · form set", traits: .sizeThatFitsLayout) {
    // كَتَبَ has forms I, II, III, IV, VI, VIII and X. IX is shown disabled.
    FlowLayout {
        Chip(ChipLabel(numeral: "I", arabic: "فَعَلَ"), isSelected: true) {}
        Chip(ChipLabel(numeral: "II", arabic: "فَعَّلَ"), isSelected: false) {}
        Chip(ChipLabel(numeral: "III", arabic: "فَاعَلَ"), isSelected: false) {}
        Chip(ChipLabel(numeral: "IV", arabic: "أَفْعَلَ"), isSelected: false) {}
        Chip(ChipLabel(numeral: "VI", arabic: "تَفَاعَلَ"), isSelected: false) {}
        Chip(ChipLabel(numeral: "VIII", arabic: "اِفْتَعَلَ"), isSelected: false) {}
        Chip(ChipLabel(numeral: "IX", arabic: "اِفْعَلَّ"), isSelected: false, isEnabled: false) {}
        Chip(ChipLabel(english: "Hollow", arabic: "أَجْوَف"), isSelected: false) {}
    }
    .padding(Midad.space4)
    .background(Midad.ground)
}

/// Every answer state: a `one` row and a `many` row before Check, then the doer row
/// of تَنْصُرُ graded with only هِيَ picked, and a wrong form.
///
/// Used by: the three answering previews below.
@MainActor private func answerChipSamples() -> some View {
    VStack(alignment: .leading, spacing: Midad.space3) {
        FlowLayout {
            Chip(ChipLabel(english: "past", arabic: "مَاضٍ"), answer: .untouched, picking: .one) {}
            Chip(ChipLabel(english: "present", arabic: "مُضَارِع"), answer: .picked, picking: .one) {}
        }
        FlowLayout {
            Chip(ChipLabel(english: "maʿrūf", arabic: "مَعْلُوم"), answer: .untouched, picking: .many) {}
            Chip(ChipLabel(english: "majhūl", arabic: "مَجْهُول"), answer: .picked, picking: .many) {}
        }
        FlowLayout {
            Chip(ChipLabel(english: "he", arabic: "هُوَ"), answer: .rest, picking: .many) {}
            Chip(ChipLabel(english: "she", arabic: "هِيَ"), answer: .correct, picking: .many) {}
            Chip(ChipLabel(english: "you (m)", arabic: "أَنْتَ"), answer: .missed, picking: .many) {}
            Chip(ChipLabel(numeral: "III", arabic: "فَاعَلَ"), answer: .wrong, picking: .one) {}
        }
    }
    .frame(width: 360, alignment: .leading)
    .padding(Midad.space4)
    .background(Midad.ground)
}

#Preview("Chips · answering, every state", traits: .sizeThatFitsLayout) { answerChipSamples() }

#Preview("Chips · answering, Night", traits: .sizeThatFitsLayout) {
    answerChipSamples().preferredColorScheme(.dark)
}

#Preview("Chips · answering, largest text", traits: .sizeThatFitsLayout) {
    answerChipSamples().environment(\.dynamicTypeSize, .accessibility5)
}
