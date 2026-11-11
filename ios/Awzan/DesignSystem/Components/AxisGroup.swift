// One axis of a chart or a parse: its label, its chips in a wrapping row, and an optional hint.

import SwiftUI

/// One axis, as Practice's chart scope and the parse card both draw it: a label
/// with an optional faint note and verdict mark, the chips in a wrapping row, and
/// an optional hint under them. An `under` group is indented behind a 2pt rule.
/// A collapsed group puts its label, chips and mark on one line, as a parse row
/// graded right is drawn.
///
///     AxisGroup("Iʿrāb", note: "select all that apply", level: .under) {
///         Chip(ChipLabel(english: "marfūʿ", arabic: "مَرْفُوع"), answer: .untouched, picking: .many) {}
///     }
///     Tense  [present مُضَارِع ✓]                 ✓      collapsed
///
/// CHOICE: named AxisGroup, after the design's "three axis groups", not AxisRow,
/// because SarfQuiz's AxisRow is a parse row's question, and a test that imports
/// both could not say either name.
///
/// Used by: ParseAxes; QuizParseAnswers, before and after Check; ChartScope, with
/// choosing chips; the gallery's AnswerBench;
/// and AxisGroupTests.
public struct AxisGroup<Chips: View>: View {
    private let label: String
    private let note: String?
    private let mark: VerdictMark?
    private let hint: String?
    private let level: AxisLevel
    private let isCollapsed: Bool
    private let chips: Chips

    @ScaledMetric(relativeTo: .footnote) private var markSize: CGFloat = 13

    /// - Parameters:
    ///   - note: a faint aside after the label: `select all that apply`, `of the muḍāriʿ`.
    ///   - mark: the row's verdict once graded, at the label's far end.
    ///   - hint: a line under the chips saying why they are as they are.
    ///   - isCollapsed: the label, the chips and the mark on one line, with no note or
    ///     hint: a parse row graded right, down to the chip it was answered with.
    // CHOICE: the group takes a hint, because the chart scope's voice group carries
    // one ("The amr has neither voice nor iʿrāb") inside the group's own spacing.
    public init(
        _ label: String,
        note: String? = nil,
        mark: VerdictMark? = nil,
        hint: String? = nil,
        level: AxisLevel,
        isCollapsed: Bool = false,
        @ViewBuilder chips: () -> Chips
    ) {
        self.label = label
        self.note = note
        self.mark = mark
        self.hint = hint
        self.level = level
        self.isCollapsed = isCollapsed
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

    @ViewBuilder
    private var group: some View {
        if isCollapsed {
            line
        } else {
            column
        }
    }

    private var column: some View {
        VStack(alignment: .leading, spacing: Midad.space2) {
            SectionLabel(label, note: note, mark: mark)
            FlowLayout { chips }
            if let hint {
                Hint(hint)
            }
        }
        .accessibilityElement(children: .contain)
    }

    private var line: some View {
        HStack(alignment: .center, spacing: Midad.space3) {
            SectionLabel(label)
                .fixedSize()
            // Sized first, so the chips take their own width and the spacer the rest.
            FlowLayout { chips }
                .layoutPriority(1)
            Spacer(minLength: 0)
            if let mark {
                mark.image(size: markSize)
            }
        }
        .accessibilityElement(children: .contain)
    }
}

// MARK: - Previews

/// The chart scope's groups (Tense, Iʿrāb under it, Voice with its hint), then a
/// graded doer row with a miss.
///
/// Used by: the group's three previews below.
@MainActor private func groupSamples() -> some View {
    AxisStack {
        AxisGroup("Tense", level: .top) {
            Chip(ChipLabel(english: "māḍī", arabic: "مَاضٍ"), isSelected: false) {}
            Chip(ChipLabel(english: "muḍāriʿ", arabic: "مُضَارِع"), isSelected: false) {}
            Chip(ChipLabel(english: "amr", arabic: "أَمْر"), isSelected: true) {}
        }
        AxisGroup("Iʿrāb", note: "needs the muḍāriʿ", level: .under) {
            Chip(ChipLabel(english: "marfūʿ"), isSelected: true, isEnabled: false) {}
            Chip(ChipLabel(english: "manṣūb"), isSelected: false, isEnabled: false) {}
            Chip(ChipLabel(english: "majzūm"), isSelected: false, isEnabled: false) {}
        }
        AxisGroup("Voice", hint: "The amr has neither voice nor iʿrāb — it is one chart on its own.", level: .top) {
            Chip(ChipLabel(english: "maʿrūf"), isSelected: true, isEnabled: false) {}
            Chip(ChipLabel(english: "majhūl"), isSelected: false, isEnabled: false) {}
        }
        AxisGroup("Form", mark: .tick, level: .top, isCollapsed: true) {
            Chip(ChipLabel(numeral: "I", arabic: "مُجَرَّد"), answer: .correct, picking: .one) {}
        }
        AxisGroup("Who the doer can be", mark: .cross, level: .top) {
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
