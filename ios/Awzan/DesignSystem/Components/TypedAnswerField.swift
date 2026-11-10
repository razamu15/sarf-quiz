// The field a student types a fully vowelled Arabic word into, and its verdict once checked.

import SwiftUI

/// A one-line Arabic field: right to left, centred, with autocorrect and spell
/// checking off, on the system's own keyboard. It looks idle, focused, or (once
/// checked) right or wrong, and once checked it shows the word and takes no more
/// typing. Return calls `onSubmit`, as Check does, once something is typed.
///
///     TypedAnswerField("Your answer", placeholder: "…", text: $typed,
///                      isFocused: $isTyping, isRight: nil) { model.check() }
///
/// CHOICE: the screen owns the focus, through `isFocused`, so the quiz screen raises
/// the keyboard as the question shows and nothing else has to.
///
/// Used by: QuizTypedAnswer, the quiz's Write the word question; the gallery's
/// TypedAnswerSample, which AnswerBench and TypedAnswerFieldTests draw.
public struct TypedAnswerField: View {
    private let label: String
    private let placeholder: String
    @Binding private var text: String
    private let isFocused: FocusState<Bool>.Binding
    private let isRight: Bool?
    private let onSubmit: () -> Void

    /// - Parameters:
    ///   - label: what VoiceOver calls the field.
    ///   - placeholder: the faint text in the empty field: `…`.
    ///   - isFocused: the screen's focus for the field; true raises the keyboard.
    ///   - isRight: nil until the answer is checked, then whether it was right.
    // CHOICE: the placeholder is required, and the screen passes `…`, so the field
    // writes no text of its own and a screen can't leave it blank by forgetting.
    public init(
        _ label: String,
        placeholder: String,
        text: Binding<String>,
        isFocused: FocusState<Bool>.Binding,
        isRight: Bool?,
        onSubmit: @escaping () -> Void
    ) {
        self.label = label
        self.placeholder = placeholder
        self._text = text
        self.isFocused = isFocused
        self.isRight = isRight
        self.onSubmit = onSubmit
    }

    public var body: some View {
        let look = TypedAnswerLook.current(isFocused: isFocused.wrappedValue, isRight: isRight)
        if look.isChecked {
            // Drawn as text, not a disabled field, which would grey the word out.
            TypedAnswerBox(look: look) {
                Text(text)
                    .lineLimit(1)
            }
            .accessibilityElement(children: .combine)
            .accessibilityLabel(label)
            .accessibilityValue(text)
        } else {
            TypedAnswerBox(look: look) {
                TextField("", text: $text, prompt: Text(placeholder).foregroundStyle(Midad.inkFaint))
                    .focused(isFocused)
                    // Spell checking follows autocorrection, so this turns both off.
                    .autocorrectionDisabled()
                    .textInputAutocapitalization(.never)
                    .submitLabel(.done)
                    .onSubmit {
                        if Self.canCheck(text) { onSubmit() }
                    }
                    .accessibilityLabel(label)
            }
        }
    }

    /// Whether a typed answer can be checked: anything but blank.
    ///
    ///     canCheck("  ")        // false
    ///     canCheck("تَدْرُسُ")   // true
    ///
    /// CHOICE: public, so the quiz screen's Check uses the same rule as Return.
    ///
    /// Used by: the body, for Return; QuizModel.checkButton, which keeps the quiz
    /// screen's Check disabled until it is true; TypedAnswerFieldTests.
    public static func canCheck(_ typed: String) -> Bool {
        !typed.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }
}

// MARK: - Previews

/// The field empty and with a word typed, the focused look drawn still, then right
/// and wrong. A real field shows the focused look when tapped.
///
/// Used by: the field's three previews below.
@MainActor private func typedSamples() -> some View {
    AnswerBench.typedAnswer
        .frame(width: 360)
        .padding(Midad.space4)
        .background(Midad.ground)
}

#Preview("TypedAnswerField · every look", traits: .sizeThatFitsLayout) { typedSamples() }

#Preview("TypedAnswerField · Night", traits: .sizeThatFitsLayout) {
    typedSamples().preferredColorScheme(.dark)
}

#Preview("TypedAnswerField · largest text", traits: .sizeThatFitsLayout) {
    typedSamples().environment(\.dynamicTypeSize, .accessibility5)
}
