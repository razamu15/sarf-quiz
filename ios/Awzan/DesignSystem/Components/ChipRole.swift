// What a chip is doing, choosing from a set or answering a question, and the look each gives it.

import SwiftUI

/// The two jobs a chip does. Choosing is Tables' forms and Practice's filters:
/// selected or not, and dashed where the set lacks the value. Answering is a row of
/// the parse card: the six answer states, with a tick box on a `many` row.
///
///     .choosing(isSelected: true, isEnabled: true)    I فَعَلَ, filled
///     .answering(.missed, picking: .many)             ☐ you (m) أَنْتَ, dashed, ✓ missed on its corner
///
/// CHOICE: one Chip with two roles, not a second chip view, so an answer chip keeps
/// the chip's slots, padding and height and the parse card reads like Practice.
///
/// Used by: Chip, which draws a role's look; ChipRoleTests.
enum ChipRole: Equatable {
    /// Choosing from a set. A chip the set lacks is disabled.
    case choosing(isSelected: Bool, isEnabled: Bool)
    /// Answering: one of the six answer states, on a row that takes one pick or many.
    case answering(AnswerState, picking: AnswerPicking)

    /// The chip's background.
    ///
    /// Used by: Chip; ChipRoleTests.
    var fill: Color {
        switch self {
        // CHOICE: a disabled chip is never filled, chosen or not, as the design's
        // disabled chip takes its chosen one's fill and ink; filled, its faint label
        // would vanish. The chosen one keeps its `selectLine` border, so Practice's greyed
        // iʿrāb group still shows its choice; Tables never has one.
        case .choosing(_, isEnabled: false): Midad.raised
        // A selected chip fills with `select`. (`sign` is only for grammar letters.)
        case .choosing(let isSelected, isEnabled: true): isSelected ? Midad.select : Midad.raised
        case .answering(let state, _): state.fill(on: .chip)
        }
    }

    /// The colour of the numeral and the English.
    ///
    /// Used by: Chip; ChipRoleTests.
    var englishInk: Color {
        switch self {
        case .choosing(_, isEnabled: false): Midad.inkFaint
        case .choosing(let isSelected, isEnabled: true): isSelected ? Midad.onSelect : Midad.ink
        case .answering(let state, _): state.englishInk(on: .chip)
        }
    }

    /// The colour of the Arabic.
    ///
    /// Used by: Chip; ChipRoleTests.
    var arabicInk: Color {
        switch self {
        case .choosing(_, isEnabled: false): Midad.inkFaint
        case .choosing(let isSelected, isEnabled: true): isSelected ? Midad.onSelect : Midad.inkMuted
        case .answering(let state, _): state.arabicInk(on: .chip)
        }
    }

    /// The border's colour: `selectLine` round a chosen chip, which keeps it while
    /// disabled, dashed.
    ///
    /// Used by: Chip; ChipRoleTests.
    var borderColor: Color {
        switch self {
        case .choosing(let isSelected, _): isSelected ? Midad.selectLine : Midad.lineStrong
        case .answering(let state, _): state.borderColor
        }
    }

    /// The border's width and dash.
    ///
    /// Used by: Chip; ChipRoleTests.
    var borderStyle: StrokeStyle {
        switch self {
        // A dashed border (not a faded chip) reads as "not available".
        case .choosing(_, isEnabled: false): StrokeStyle(lineWidth: 1, dash: [4, 3])
        case .choosing(_, isEnabled: true): StrokeStyle(lineWidth: 1)
        case .answering(let state, _): state.borderStyle
        }
    }

    /// Whether the chip draws a tick box before its label: an answer on a `many`
    /// row, before Check and after it, so grading never changes the chip's width.
    ///
    /// Used by: Chip; ChipRoleTests.
    var showsTickBox: Bool {
        switch self {
        case .choosing: false
        case .answering(_, let picking): picking == .many
        }
    }

    /// Whether the tick box is ticked.
    ///
    /// Used by: Chip; ChipRoleTests.
    var isTicked: Bool {
        switch self {
        case .choosing: false
        case .answering(let state, _): TickBox.isTicked(for: state)
        }
    }

    /// The colour of a graded chip's tick box, its edge and its tick; nil before grading,
    /// when the box has its own colours.
    ///
    /// Used by: Chip; ChipRoleTests.
    var gradedTickBoxInk: Color? {
        switch self {
        case .choosing, .answering(.untouched, _), .answering(.picked, _): nil
        case .answering(.correct, _), .answering(.wrong, _): Midad.ink
        case .answering(.missed, _): Midad.lineStrong
        case .answering(.rest, _): Midad.line
        }
    }

    /// The ✓ or ✕ on the chip's corner, once graded.
    ///
    /// Used by: Chip; ChipRoleTests.
    var mark: VerdictMark? {
        switch self {
        case .choosing: nil
        case .answering(let state, _): state.mark
        }
    }

    /// The verdict word beside the mark on the corner: `missed`.
    ///
    /// Used by: Chip; ChipRoleTests.
    var verdictText: String? {
        switch self {
        case .choosing: nil
        case .answering(let state, _): state.verdictText(followsLabel: false)
        }
    }

    /// A wrong pick has its numeral and English struck through.
    ///
    /// Used by: Chip; ChipRoleTests.
    var strikesEnglish: Bool {
        switch self {
        case .choosing: false
        case .answering(let state, _): state.strikesEnglish
        }
    }

    /// Whether the chip is a button at all. A graded answer is drawn without one.
    ///
    /// CHOICE: not a disabled button, because a disabled plain button dims its label,
    /// and a graded chip must keep its verdict colours.
    ///
    /// Used by: Chip; ChipRoleTests.
    var isButton: Bool {
        switch self {
        case .choosing: true
        case .answering(let state, _): !state.isGraded
        }
    }

    /// Whether the button takes taps. A chip the set lacks does not.
    ///
    /// Used by: Chip; ChipRoleTests.
    var isEnabled: Bool {
        switch self {
        case .choosing(_, let isEnabled): isEnabled
        case .answering: true
        }
    }

    /// The answer's state, which the chip cross-fades between. Nil while choosing,
    /// where a change of selection is not faded.
    ///
    /// Used by: Chip; ChipRoleTests.
    var answerState: AnswerState? {
        switch self {
        case .choosing: nil
        case .answering(let state, _): state
        }
    }

    /// What VoiceOver says the chip is.
    ///
    /// Used by: Chip; ChipRoleTests.
    var accessibilityTraits: AccessibilityTraits {
        switch self {
        // VoiceOver announces whether each chip is selected.
        case .choosing(let isSelected, _): isSelected ? [.isButton, .isSelected] : .isButton
        case .answering(let state, let picking): picking.accessibilityTraits(in: state)
        }
    }
}
