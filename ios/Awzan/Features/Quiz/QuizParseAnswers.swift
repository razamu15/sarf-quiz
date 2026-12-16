// The parse card's rows: every chip to tap before Check; after it, a right row down to its pick and a missed row open.

import SarfQuiz
import SwiftUI

// CHOICE: a row answered right is one line of its own, its label, the chip picked and
// ✓, as the spec collapses it, not the design's one Arabic line shared by every right
// row. The owner has not picked between the two.
// CHOICE: the rows are drawn from AxisStack, AxisGroup and Chip, before Check and
// after it alike, in the look the model gives each chip.
/// The parse card's answer area: one labelled row of chips per axis, Iʿrāb under
/// Tense behind a rule, in the shape Practice's chart scope has. Before Check a
/// `many` row shows its tick boxes. Once checked, each row's label takes its ✓ or
/// ✕; a right row collapses to one line, keeping only the chip it was answered
/// with, and a row with a miss keeps every chip, each in its state. A missed row
/// that has something to explain gets an Explain button before its ✕.
///
///     before   Form I II X · Tense past present · ┃ Iʿrāb ☐ marfūʿ … · Voice · Pronoun ☐ he ☐ she …
///     checked  Form ✓ I · Tense ✓ present · ┃ Iʿrāb ✓ marfūʿ · Voice ✓ maʿrūf · Pronoun ✕ (every chip)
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
    /// What an Explain button does: the screen opens that row's card.
    var openWhy: (ParseAxis) -> Void = { _ in }
    /// What a callout blurs; every row but the one it points at, while one is up.
    var guideBlur: QuizGuideBlur = .off
    /// What a tap on a chip does: the model's tapChip(_:in:).
    let tap: (OptionKey, ParseAxis) -> Void

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        AxisStack {
            ForEach(rows) { row in
                // The note says how to answer, so it goes once the row is answered.
                AxisGroup(row.label, note: row.isCorrect == nil ? row.note : nil, mark: row.verdict, level: row.level,
                          isCollapsed: row.isCorrect == true,
                          why: whyRows.contains(row.axis) ? AnswerSheetButton(QuizCopy.why) { openWhy(row.axis) } : nil) {
                    ForEach(Self.chipsShown(in: row)) { chip in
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

    /// The chips a row shows: every one, until the row is graded right; then only
    /// the ones it was answered with, since the others have done their work.
    ///
    ///     Tense, right    present
    ///     doer, missed    he · she ✓ · you (m) ✓ missed · you (f)
    ///
    /// Used by: the body.
    private static func chipsShown(in row: QuizModel.ShownParseRow) -> [QuizModel.ShownChip] {
        switch row.isCorrect {
        case true?:       return row.chips.filter { $0.state == .correct }
        case false?, nil: return row.chips
        }
    }
}

#if DEBUG
/// تَنْصُرُ's card, checked with the doer row missed: four rows down to their pick, the doer row open.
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
