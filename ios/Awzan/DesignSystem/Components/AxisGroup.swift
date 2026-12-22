// One row of a parse card: its label, its chips in a wrapping row, and once graded its verdict, its outline and its Explain button.

import SwiftUI

/// What a row's head says after its label and mark.
///
///     howToAnswer(select all that apply)   before Check, in a tinted tag
///     found(1 of 2 found)                  after Check, in `correct`
///
/// Used by: AxisGroup, which draws it; QuizParseAnswers, which picks it; the gallery's AnswerBench.
public enum AxisGroupAside: Equatable, Sendable {
    case howToAnswer(String)
    case found(String)
}

/// One axis, as the parse card draws it: a label with its verdict mark and an optional
/// aside, and the chips in a wrapping row. An `under` group is indented behind a 2pt rule.
///
/// Check moves nothing: the head keeps room for the Explain button from the first draw,
/// every chip stays, and a missed row's outline is drawn round it without taking space.
///
///     AxisGroup("Iʿrāb", aside: .howToAnswer("select all that apply"), level: .under) {
///         Chip(ChipLabel(english: "marfūʿ", arabic: "مَرْفُوع"), answer: .untouched, picking: .many) {}
///     }
///
///     ╭───────────────────────────────────╮
///     │ Voice ✕               [ Explain › ] │   a missed row: a tap anywhere on it explains
///     │ [maʿrūf مَعْرُوف] [majhūl مَجْهُول]      │
///     ╰───────────────────────────────────╯
///
/// CHOICE: named AxisGroup, after the design's "three axis groups", not AxisRow,
/// because SarfQuiz's AxisRow is a parse row's question, and a test that imports
/// both could not say either name.
///
/// Used by: QuizParseAnswers, before and after Check; the gallery's AnswerBench; and
/// AxisGroupTests.
public struct AxisGroup<Chips: View>: View {
    private let label: String
    private let aside: AxisGroupAside?
    private let mark: VerdictMark?
    private let level: AxisLevel
    private let why: AnswerSheetButton?
    private let chips: Chips

    @ScaledMetric(relativeTo: .footnote) private var markSize: CGFloat = 13
    @ScaledMetric(relativeTo: .footnote) private var headHeight = AxisGroupWhyButton.height

    /// - Parameters:
    ///   - aside: how to answer the row, or how much of it was found; nil draws none.
    ///   - mark: the row's verdict once graded, beside its label. A ✕ outlines the row.
    ///   - why: the Explain button at the head's far end, whose action a tap anywhere on
    ///     the row does too; nil draws none, and the row takes no taps.
    public init(
        _ label: String,
        aside: AxisGroupAside? = nil,
        mark: VerdictMark? = nil,
        level: AxisLevel,
        why: AnswerSheetButton? = nil,
        @ViewBuilder chips: () -> Chips
    ) {
        self.label = label
        self.aside = aside
        self.mark = mark
        self.level = level
        self.why = why
        self.chips = chips()
    }

    public var body: some View {
        switch level {
        case .top:
            group
        case .under:
            group
                // 12pt between the rule and the chips, after the rule itself.
                .padding(.leading, Self.ruleWidth + Midad.space3)
                .overlay(alignment: .leading) {
                    Rectangle()
                        .fill(Midad.line)
                        .frame(width: Self.ruleWidth)
                }
                // 8pt between the stack's edge and the rule.
                .padding(.leading, Midad.space2)
        }
    }

    // CHOICE: the rule is 2pt, as the design draws it; no token holds a rule's width.
    private static var ruleWidth: CGFloat { 2 }

    /// How far a missed row's outline stands off the row.
    private static var outlineMargin: CGFloat { 7 }

    @ViewBuilder private var group: some View {
        if let why {
            // The chips are graded and take no taps, so one tap area covers the row.
            // VoiceOver has the Explain button.
            column
                .contentShape(Rectangle().inset(by: -Self.outlineMargin))
                .onTapGesture(perform: why.action)
        } else {
            column
        }
    }

    private var column: some View {
        VStack(alignment: .leading, spacing: Midad.space2) {
            head
            // 10pt between lines leaves room for the marks on the chips' corners.
            FlowLayout(lineSpacing: 10) { chips }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .overlay {
            if mark == .cross {
                RoundedRectangle(cornerRadius: Midad.radiusMd, style: .continuous)
                    .inset(by: -Self.outlineMargin)
                    .stroke(Midad.wrong, lineWidth: 1.5)
                    .allowsHitTesting(false)
            }
        }
        .accessibilityElement(children: .contain)
    }

    /// The label, its mark and aside, and the Explain button at the far end. At the largest
    /// text, where they don't fit side by side, each goes under the last.
    private var head: some View {
        ViewThatFits(in: .horizontal) {
            HStack(alignment: .center, spacing: Midad.space2) {
                name
                asideText
                Spacer(minLength: 0)
                if let why { AxisGroupWhyButton(button: why) }
            }
            VStack(alignment: .leading, spacing: Midad.space2) {
                name
                asideText
                if let why { AxisGroupWhyButton(button: why) }
            }
        }
        .frame(minHeight: headHeight)
    }

    private var name: some View {
        HStack(alignment: .center, spacing: Midad.space2) {
            Text(label.bidiIsolated)
                .typeStyle(.label)
                .foregroundStyle(Midad.inkMuted)
            if let mark { mark.image(size: markSize) }
        }
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(.isHeader)
    }

    @ViewBuilder private var asideText: some View {
        switch aside {
        case .howToAnswer(let words):
            Text(words.bidiIsolated)
                .fontWeight(.semibold)
                .typeStyle(.caption)
                .foregroundStyle(Midad.selectLine)
                .padding(.horizontal, Midad.space2)
                .padding(.vertical, 2)
                .background(Midad.selectSoft, in: RoundedRectangle(cornerRadius: Midad.radiusXs, style: .continuous))
        case .found(let words):
            Text(words.bidiIsolated)
                .typeStyle(.label)
                .foregroundStyle(Midad.correct)
        case nil:
            EmptyView()
        }
    }
}

// MARK: - Previews

/// Tense, Iʿrāb under it, Voice, then a graded form row and a doer row with a miss.
///
/// Used by: the group's three previews below.
@MainActor private func groupSamples() -> some View {
    AxisStack {
        AxisGroup("Tense", level: .top) {
            Chip(ChipLabel(english: "māḍī", arabic: "مَاضٍ"), isSelected: false) {}
            Chip(ChipLabel(english: "muḍāriʿ", arabic: "مُضَارِع"), isSelected: false) {}
            Chip(ChipLabel(english: "amr", arabic: "أَمْر"), isSelected: true) {}
        }
        AxisGroup("Iʿrāb", aside: .howToAnswer("needs the muḍāriʿ"), level: .under) {
            Chip(ChipLabel(english: "marfūʿ"), isSelected: true, isEnabled: false) {}
            Chip(ChipLabel(english: "manṣūb"), isSelected: false, isEnabled: false) {}
            Chip(ChipLabel(english: "majzūm"), isSelected: false, isEnabled: false) {}
        }
        AxisGroup("Voice", level: .top) {
            Chip(ChipLabel(english: "maʿrūf"), isSelected: true, isEnabled: false) {}
            Chip(ChipLabel(english: "majhūl"), isSelected: false, isEnabled: false) {}
        }
        AxisGroup("Form", mark: .tick, level: .top) {
            Chip(ChipLabel(numeral: "I", arabic: "مُجَرَّد"), answer: .correct, picking: .one) {}
            Chip(ChipLabel(numeral: "II", arabic: "فَعَّلَ"), answer: .rest, picking: .one) {}
        }
        AxisGroup("Pronoun", aside: .found("1 of 2 found"), mark: .cross, level: .top,
                  why: AnswerSheetButton("Explain") {}) {
            Chip(ChipLabel(english: "he", arabic: "هُوَ"), answer: .rest, picking: .many) {}
            Chip(ChipLabel(english: "she", arabic: "هِيَ"), answer: .correct, picking: .many) {}
            Chip(ChipLabel(english: "you (m)", arabic: "أَنْتَ"), answer: .missed, picking: .many) {}
            Chip(ChipLabel(english: "you (f)", arabic: "أَنْتِ"), answer: .rest, picking: .many) {}
        }
    }
    .frame(width: 360, alignment: .leading)
    .padding(Midad.space4)
    .background(Midad.ground)
}

#Preview("AxisGroup · top, under, hint, graded", traits: .sizeThatFitsLayout) { groupSamples() }

#Preview("AxisGroup · Night", traits: .sizeThatFitsLayout) {
    groupSamples().preferredColorScheme(.dark)
}

#Preview("AxisGroup · largest text", traits: .sizeThatFitsLayout) {
    groupSamples().environment(\.dynamicTypeSize, .accessibility5)
}
