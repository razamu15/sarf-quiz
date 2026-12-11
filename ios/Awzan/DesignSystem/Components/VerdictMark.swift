// The ✓ and ✕ that say right or wrong, each in its own colour.

import SwiftUI

/// A tick or a cross, drawn in `correct` or `wrong`, or on the answer sheet's verdict
/// in `correct` or `missedVerdict`. The mark is never the only signal: a fill, a
/// border or a word goes with it.
///
/// CHOICE: one type for every ✓ and ✕ in the app, carrying its own colours, so a
/// tick can never be drawn in `wrong` or `missedVerdict`.
///
/// Used by: AnswerState and ChipRole, for a graded option's or chip's mark;
/// SectionLabel and AxisGroup, for a parse row's verdict; Pill, for its tick;
/// QuizBar, for the endless score; AnswerSheet, for its verdict; AnswerDiff, for
/// its lines' labels; QuizModel.ShownParseRow.verdict and
/// QuizModel.AnswerSheetContent.verdict, which pick it.
public enum VerdictMark: CaseIterable, Sendable {
    /// ✓, in `correct`: a right answer, picked or missed.
    case tick
    /// ✕, in `wrong`: a wrong pick, or a row with a miss.
    case cross

    /// The SF Symbol drawn.
    public var symbolName: String {
        switch self {
        case .tick: "checkmark"
        case .cross: "xmark"
        }
    }

    public var color: Color {
        switch self {
        case .tick: Midad.correct
        case .cross: Midad.wrong
        }
    }

    /// The colour of the answer sheet's verdict, the mark and its word: a ✓ in `correct`,
    /// a ✕ in `missedVerdict`, so a miss there reads as one. Everywhere else a ✕ is `wrong`.
    ///
    /// Used by: AnswerSheetHead and HistoryVerdictSection, for the verdict's mark and word.
    public var answerSheetColor: Color {
        switch self {
        case .tick: Midad.correct
        case .cross: Midad.missedVerdict
        }
    }

    /// What VoiceOver says for the mark.
    public var accessibilityName: String {
        switch self {
        case .tick: "correct"
        case .cross: "wrong"
        }
    }

    /// The mark at a size in points. The caller scales the size with Dynamic Type.
    ///
    /// Used by: SectionLabel, Pill, Chip, AnswerOptionButton, QuizBar, AnswerDiff, and
    /// the gallery's AnswerStateSwatch.
    public func image(size: CGFloat) -> some View {
        image(size: size, color: color)
    }

    /// The mark at a size in points, in the answer sheet's verdict colour.
    ///
    /// Used by: AnswerSheetHead and HistoryVerdictSection, for the verdict.
    public func answerSheetImage(size: CGFloat) -> some View {
        image(size: size, color: answerSheetColor)
    }

    /// The mark in one of its own two colours.
    ///
    /// Used by: image(size:) and answerSheetImage(size:).
    private func image(size: CGFloat, color: Color) -> some View {
        Image(systemName: symbolName)
            .font(.system(size: size, weight: .bold))
            .foregroundStyle(color)
            .accessibilityLabel(accessibilityName)
    }
}

#Preview("VerdictMark · both", traits: .sizeThatFitsLayout) {
    HStack(spacing: Midad.space4) {
        VerdictMark.tick.image(size: 15)
        VerdictMark.cross.image(size: 15)
        VerdictMark.tick.image(size: 22)
        VerdictMark.cross.image(size: 22)
    }
    .padding(Midad.space4)
    .background(Midad.ground)
}

#Preview("VerdictMark · Night", traits: .sizeThatFitsLayout) {
    HStack(spacing: Midad.space4) {
        VerdictMark.tick.image(size: 15)
        VerdictMark.cross.image(size: 15)
    }
    .padding(Midad.space4)
    .background(Midad.ground)
    .preferredColorScheme(.dark)
}
