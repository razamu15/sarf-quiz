// The parse card's rows: every chip to tap before Check, and the same chips graded after it.

import SarfQuiz
import SwiftUI

// CHOICE: the rows are drawn from AxisStack, AxisGroup and Chip, before Check and
// after it alike, in the look the model gives each chip.
/// The parse card's answer area: one labelled row of chips per axis, Iʿrāb under
/// Tense behind a rule, in the shape Practice's chart scope has. A `many` row shows its
/// tick boxes and says it takes several.
///
/// Check moves nothing: every row keeps every chip, in its place and at its width. Each
/// label takes its ✓ or ✕ and each chip its state. A missed row is outlined, and one that
/// has something to explain gets an Explain button; a tap anywhere on it explains it too.
///
///     before   Voice [select all that apply]   ☐ maʿrūf  ☑ majhūl
///     checked  Voice ✕            [ Explain › ]  ☐ maʿrūf (✓ missed)  ☑ majhūl (✕)
///
/// Each row carries its axis as its id, so the screen can scroll to the first missed one,
/// and the first row and the first row with an Explain button are marked for the callouts.
///
/// Used by: the Quiz screen, for a parse card.
struct QuizParseAnswers: View {
    let rows: [QuizModel.ShownParseRow]
    // CHOICE: no Explain buttons unless they are given, so History's saved cards draw as before.
    /// The missed rows that get an Explain button; empty before Check, and with the setting off.
    var whyRows: Set<ParseAxis> = []
    /// What an Explain button, or a tap on its row, does: the screen opens that row's card.
    var openWhy: (ParseAxis) -> Void = { _ in }
    /// What a callout blurs; every row but the one it points at, while one is up.
    var guideBlur: QuizGuideBlur = .off
    /// What a tap on a chip does: the model's tapChip(_:in:).
    let tap: (OptionKey, ParseAxis) -> Void

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        AxisStack {
            ForEach(rows) { row in
                AxisGroup(row.label, aside: row.aside, mark: row.verdict, level: row.level,
                          why: whyRows.contains(row.axis) ? AnswerSheetButton(QuizCopy.why) { openWhy(row.axis) } : nil) {
                    ForEach(row.chips) { chip in
                        Chip(chip.label, answer: chip.state, picking: row.picking) { tap(chip.key, row.axis) }
                    }
                }
                .id(row.axis)
                .quizGuideAnchor(row.axis == rows.first?.axis ? .firstParseRow : nil)
                .quizGuideAnchor(row.axis == firstWhyAxis ? .firstWhyRow : nil)
                .quizGuideBlur(guideBlur, unless: guideTargets(of: row.axis), reduceMotion: reduceMotion)
            }
        }
    }

    /// The callout targets a row is: the first row, the first with an Explain button, both, or neither.
    private func guideTargets(of axis: ParseAxis) -> [QuizGuideTarget] {
        (axis == rows.first?.axis ? [.firstParseRow] : []) + (axis == firstWhyAxis ? [.firstWhyRow] : [])
    }

    /// The first row, in card order, that has an Explain button; nil when none has.
    private var firstWhyAxis: ParseAxis? {
        rows.first { whyRows.contains($0.axis) }?.axis
    }
}

#if DEBUG
/// تَنْصُرُ's card, checked with the doer row missed.
///
/// Used by: the two previews below.
@MainActor private func checkedCard() -> some View {
    func row(_ axis: ParseAxis, _ label: String, _ level: AxisLevel, _ picking: AnswerPicking,
             _ chips: [(OptionKey, ChipLabel, AnswerState)], isCorrect: Bool) -> QuizModel.ShownParseRow {
        QuizModel.ShownParseRow(
            axis: axis, label: label, note: nil, level: level, picking: picking,
            chips: chips.map { QuizModel.ShownChip(key: $0.0, label: $0.1, state: $0.2) }, isCorrect: isCorrect)
    }
    return QuizParseAnswers(rows: [
        row(.form, "Form", .top, .one, [
            (.form(.i), ChipLabel(numeral: "I", arabic: "مُجَرَّد"), .correct),
            (.form(.ii), ChipLabel(numeral: "II", arabic: "فَعَّلَ"), .rest),
        ], isCorrect: true),
        row(.tense, "Tense", .top, .one, [
            (.tense(.madi), ChipLabel(english: "past", arabic: "مَاضٍ"), .rest),
            (.tense(.mudari), ChipLabel(english: "present", arabic: "مُضَارِع"), .correct),
        ], isCorrect: true),
        row(.mood, "Iʿrāb", .under, .many, [
            (.irabState(.raf), ChipLabel(english: "marfūʿ", arabic: "مَرْفُوع"), .correct),
        ], isCorrect: true),
        row(.doer, "Pronoun", .top, .many, [
            (.pronounSlot(.p3ms), ChipLabel(english: "he", arabic: "هُوَ"), .rest),
            (.pronounSlot(.p3fs), ChipLabel(english: "she", arabic: "هِيَ"), .correct),
            (.pronounSlot(.p2ms), ChipLabel(english: "you (m)", arabic: "أَنْتَ"), .missed),
            (.pronounSlot(.p2fs), ChipLabel(english: "you (f)", arabic: "أَنْتِ"), .rest),
        ], isCorrect: false),
    ], whyRows: [.doer], openWhy: { _ in }) { _, _ in }
    .frame(width: 360)
    .padding(Midad.space4)
    .background(Midad.ground)
}

#Preview("QuizParseAnswers · checked, Paper", traits: .sizeThatFitsLayout) { checkedCard() }

#Preview("QuizParseAnswers · checked, Night", traits: .sizeThatFitsLayout) {
    checkedCard().preferredColorScheme(.dark)
}
#endif
