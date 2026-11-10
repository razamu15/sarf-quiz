// The ✓ and ✕ that say right or wrong, each in its own colour.

import SwiftUI

/// A tick or a cross, drawn in `correct` or `wrong`. The mark is never the only
/// signal: a fill, a border or a word goes with it.
///
/// CHOICE: one type for every ✓ and ✕ in the app, carrying its own colour, so a
/// tick can never be drawn in `wrong`.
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

    /// What VoiceOver says for the mark.
    public var accessibilityName: String {
        switch self {
        case .tick: "correct"
        case .cross: "wrong"
        }
    }

    /// The mark at a size in points. The caller scales the size with Dynamic Type.
    ///
    /// Used by: SectionLabel, Pill, Chip, AnswerOptionButton, QuizBar, AnswerSheet,
    /// AnswerDiff, and the gallery's AnswerStateSwatch.
    public func image(size: CGFloat) -> some View {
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
