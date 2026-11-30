// The four looks of the typed-answer field: idle, focused, and right or wrong once checked.

import SwiftUI

/// How the typed-answer field looks, worked out each time it draws from whether it
/// has focus and, once checked, whether the word was right. A checked field keeps
/// its verdict whatever its focus.
///
///     idle      raised, `lineStrong` border
///     focused   raised, `selectLine` border and the focus ring
///     correct   `correctSoft`, `correct` border
///     wrong     `wrongSoft`, `wrong` border
///
/// Used by: TypedAnswerField, which works it out; TypedAnswerBox, which draws it;
/// the gallery's AnswerBench; TypedAnswerLookTests.
public enum TypedAnswerLook: CaseIterable, Sendable {
    case idle
    case focused
    case correct
    case wrong

    /// The look for a field with or without focus. `isRight` is nil until the
    /// answer is checked.
    ///
    /// Used by: TypedAnswerField; TypedAnswerLookTests.
    public static func current(isFocused: Bool, isRight: Bool?) -> TypedAnswerLook {
        switch isRight {
        case true?: .correct
        case false?: .wrong
        case nil: isFocused ? .focused : .idle
        }
    }

    /// A checked field takes no more typing.
    ///
    /// Used by: TypedAnswerField, which shows a checked word as text;
    /// TypedAnswerLookTests.
    public var isChecked: Bool {
        switch self {
        case .idle, .focused: false
        case .correct, .wrong: true
        }
    }

    /// The box's background: `raised` until checked, then the verdict's soft colour.
    ///
    /// Used by: TypedAnswerBox; TypedAnswerLookTests.
    public var fill: Color {
        switch self {
        case .idle, .focused: Midad.raised
        case .correct: Midad.correctSoft
        case .wrong: Midad.wrongSoft
        }
    }

    /// The box's 1.5pt border.
    ///
    /// Used by: TypedAnswerBox; TypedAnswerLookTests.
    public var borderColor: Color {
        switch self {
        case .idle: Midad.lineStrong
        case .focused: Midad.selectLine
        case .correct: Midad.correct
        case .wrong: Midad.wrong
        }
    }

    /// The focus ring while typing; no shadow otherwise.
    ///
    /// Used by: TypedAnswerBox; TypedAnswerLookTests.
    public var shadow: MidadShadow? {
        switch self {
        case .focused: .focusRing
        case .idle, .correct, .wrong: nil
        }
    }
}
